%% Task C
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
styles = cw.cw_material_styles();
perplexities = [5 15]; %perplexity numbers
rng(0,'twister');

%% Cylinder (P4 force)
[Xc, yC] = cw.cw_get_shape_material_data(S, 'cylinder', 'p4_force');
Xcz = zscore(Xc); %standardize

figure('Name','C1 - t-SNE (Cylinder, P4 force)','Color','w');
tiledlayout(1,2,'Padding','compact','TileSpacing','compact');
lossVals = zeros(1,numel(perplexities));
for i = 1:numel(perplexities)
    p = perplexities(i);
    nexttile;
    [Y, loss] = tsne(Xcz, 'NumDimensions', 2, 'Perplexity', p, ...
        'Standardize', false, 'Verbose', 0);
    lossVals(i) = loss;
    hold on;
    grid on;
    title(sprintf('Cylinder P4 FORCE | perplexity=%d | loss=%.4f', p, loss));
    xlabel('t-SNE 1'); ylabel('t-SNE 2');
    cw.cw_scatter2_by_material(Y, yC, styles);
    % Only show legend on the rightmost subplot
    if i == numel(perplexities)
        legend({'PLA','TPU','Rubber'},'Location','bestoutside','FontSize',10);
    end
end

disp('Cylinder t-SNE losses:');
for i = 1:numel(perplexities)
    fprintf('perplexity=%d -> loss=%.6f\n', perplexities(i), lossVals(i));
end

%% Oblong (P4 force)
[Xo, yO] = cw.cw_get_shape_material_data(S, 'oblong', 'p4_force');
Xoz = zscore(Xo);

figure('Name','C2 - t-SNE (Oblong, P4 force)','Color','w');
tiledlayout(1,2,'Padding','compact','TileSpacing','compact');
lossVals2 = zeros(1,numel(perplexities));
for i = 1:numel(perplexities)
    p = perplexities(i);
    nexttile;
    [Y, loss] = tsne(Xoz, 'NumDimensions', 2, 'Perplexity', p, ...
        'Standardize', false, 'Verbose', 0);
    lossVals2(i) = loss;
    hold on;
    grid on;
    title(sprintf('Oblong P4 FORCE | perplexity=%d | loss=%.4f', p, loss));
    xlabel('t-SNE 1'); ylabel('t-SNE 2');
    cw.cw_scatter2_by_material(Y, yO, styles);
    % Only show legend on the rightmost subplot
    if i == numel(perplexities)
        legend({'PLA','TPU','Rubber'},'Location','bestoutside','FontSize',10);
    end
end

disp('Oblong t-SNE losses:');
for i = 1:numel(perplexities)
    fprintf('perplexity=%d -> loss=%.6f\n', perplexities(i), lossVals2(i));
end

%% Hexagon (P4 force)
[Xh, yH] = cw.cw_get_shape_material_data(S, 'hexagon', 'p4_force');
Xhz = zscore(Xh);

figure('Name','C3 - t-SNE (Hexagon, P4 force)','Color','w');
tiledlayout(1,2,'Padding','compact','TileSpacing','compact');
lossVals3 = zeros(1,numel(perplexities));
for i = 1:numel(perplexities)
    p = perplexities(i);
    nexttile;
    [Yh, loss] = tsne(Xhz, 'NumDimensions', 2, 'Perplexity', p, ...
        'Standardize', false, 'Verbose', 0);
    lossVals3(i) = loss;
    hold on;
    grid on;
    title(sprintf('Hexagon P4 FORCE | perplexity=%d | loss=%.4f', p, loss));
    xlabel('t-SNE 1'); ylabel('t-SNE 2');
    cw.cw_scatter2_by_material(Yh, yH, styles);
    % Only show legend on the rightmost subplot
    if i == numel(perplexities)
        legend({'PLA','TPU','Rubber'},'Location','bestoutside','FontSize',10);
    end
end

disp('Hexagon t-SNE losses:');
for i = 1:numel(perplexities)
    fprintf('perplexity=%d -> loss=%.6f\n', perplexities(i), lossVals3(i));
end

