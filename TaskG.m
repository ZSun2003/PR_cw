%% Task G
clear; 
close all; 
clc;
baseDir = fileparts(mfilename('fullpath'));
addpath(baseDir);
dataDir = baseDir;
if exist(fullfile(dataDir,'extracted_dataset.mat'),'file')
    load(fullfile(dataDir,'extracted_dataset.mat'),'S');
else
    S = cw.cw_build_extracted_dataset(dataDir);
end
rng(0,'twister');

%% Build dataset (displacement)
[X, y] = build_9class_dataset(S, 'all_disp');

%% Train/test split
cv = cvpartition(y, 'HoldOut', 0.15); %0.15 for test set
Xtrain_raw = X(training(cv), :);
ytrain = y(training(cv));
Xtest_raw = X(test(cv), :);
ytest = y(test(cv));

%% Standardise (for training set only)
muX = mean(Xtrain_raw, 1);
sigX = std(Xtrain_raw, 0, 1);
sigX(sigX == 0) = 1;
Xtrain_z = (Xtrain_raw - muX) ./ sigX;
Xtest_z  = (Xtest_raw  - muX) ./ sigX;

%% PCA (for training set only)
[coeff, scoreTrain, ~, ~, explained, muPCA] = pca(Xtrain_z);

cumExpl = cumsum(explained);
numPC = find(cumExpl >= 99, 1, 'first');
Xtrain = scoreTrain(:, 1:numPC);
Xtest  = (Xtest_z - muPCA) * coeff(:, 1:numPC);

fprintf('Using DISPLACEMENT features (27D) + PCA(train-only): %d PCs, %.2f%% cumulative variance\n', ...
    numPC, cumExpl(numPC));

%% Bagging model
numTrees = 100; 
Mdl = TreeBagger(numTrees, Xtrain, ytrain, ...
    'Method','classification', ...
    'OOBPrediction','on', ...
    'NumPredictorsToSample', size(Xtrain,2), ...
    'MaxNumSplits', 10); 

% OOB error curve
oobErr = oobError(Mdl);

figure('Name','G1a - OOB error vs number of trees','Color','w');
plot(oobErr, 'LineWidth', 1.2,'Color', [0 0 1]);
grid on;
xlabel('Number of grown trees');
ylabel('Out-of-bag classification error');
title(sprintf('Bagging OOB Error (numTrees=%d)', numTrees));

%% Visualise two trees
view(Mdl.Trees{1}, 'Mode', 'graph');
view(Mdl.Trees{2}, 'Mode', 'graph');

%% Evaluation and confusion matrix
[ypredCell, ~] = predict(Mdl, Xtest);
ypred = categorical(string(ypredCell), categories(y));

acc = mean(ypred == ytest);
fprintf('Test accuracy: %.2f%% (%d/%d)\n', 100*acc, sum(ypred==ytest), numel(ytest));

% labels
oldCats = categories(ytest);
% Replace underscore with dash (avoid subscript rendering)
newCats = replace(oldCats, "_", "-");
ytest = renamecats(ytest, oldCats, newCats);
ypred = renamecats(ypred, oldCats, newCats);

figure('Name','G1c - Confusion Matrix (9-class Bagging)','Color','w');
cm = confusionchart(ytest, ypred);
cm.RowSummary = 'off';
cm.ColumnSummary = 'off';
title(sprintf('Bagging Confusion Matrix (Accuracy %.2f%%)', 100*acc));
xlabel('Predicted Class');
ylabel('True Class');

%% Local functions
function [X, y] = build_9class_dataset(S, fieldName)
fieldName = char(fieldName);
X = [];
labels = strings(0,1);

for i = 1:numel(S.objects)
    Xi = S.objects(i).(fieldName);
    X = [X; Xi]; 
    labels = [labels; repmat(string(S.objects(i).label), size(Xi,1), 1)];
end

classOrder = { ...
    'cylinder_PLA','cylinder_TPU','cylinder_Rubber', ...
    'oblong_PLA','oblong_TPU','oblong_Rubber', ...
    'hexagon_PLA','hexagon_TPU','hexagon_Rubber'};

y = categorical(labels, classOrder);
end
