%% Task E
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

%% Configurations (make the program more flexible)
SHAPE = "hexagon"; % "hexagon" or "oblong"
FIELD = "p4_force"; % "p4_force" or "p4_disp"
CLUSTER_METHOD = "kmeans"; % "hier" or "kmeans"
DIST_METRIC = "euclidean"; % "euclidean" or  "manhattan" or "minkowski"
MINKOWSKI_P = 3; % only used when DIST_METRIC == "minkowski"
K = 3;

DATA_TYPE  = pretty_field(FIELD);
[AX1,AX2,AX3] = axis_labels(FIELD);
if DIST_METRIC == "minkowski"
    METRIC_STR = DIST_METRIC + ", p=" + string(MINKOWSKI_P);
else
    METRIC_STR = DIST_METRIC;
end
METHOD_STR = upper(CLUSTER_METHOD);
FIG_GROUND  = "E1a - Ground truth (" + SHAPE + ", " + DATA_TYPE + ")";
FIG_CLUSTER = "E1 - Clustering - " + SHAPE;
TITLE_GROUND = SHAPE + " - " + DATA_TYPE + " (3D scatter, colours by material)";
TITLE_B = SHAPE + " - " + DATA_TYPE + " | " + METHOD_STR + " (" + METRIC_STR + ")";
styles = cw.cw_material_styles();
[X, yMat] = cw.cw_get_shape_material_data(S, char(SHAPE), char(FIELD)); % 63x3
Xz = zscore(X);

%% Scatter (ground truth)
figure('Name', FIG_GROUND, 'Color','w');
hold on; 
grid on; 
axis equal;
title(TITLE_GROUND);
xlabel(AX1); ylabel(AX2); zlabel(AX3);
hMat = cw.cw_scatter3_by_material(X, yMat, styles);
legend(hMat, string(categories(yMat)), 'Location','best');
view(-75, 30);

%% Compare two metrics in one figure

DIST1 = DIST_METRIC; %euclidean is chosen
P1    = MINKOWSKI_P; %not used for euclidean

if DIST1 == "minkowski"
    METRIC_STR1 = DIST1 + ", p=" + string(P1);
else
    METRIC_STR1 = DIST1;
end
idxC1 = cluster_3(Xz, K, CLUSTER_METHOD, DIST1, P1);

% second metric
DIST2 = "minkowski";
P2    = 3;

METRIC_STR2 = DIST2 + ", p=" + string(P2);
idxC2 = cluster_3(Xz, K, CLUSTER_METHOD, DIST2, P2);

figure('Name', "E1 - Metric Comparison - " + SHAPE, 'Color','w');
tiledlayout(1,2,'Padding','compact','TileSpacing','compact');

nexttile;
hold on; grid on; axis equal;

title(SHAPE + " - " + DATA_TYPE + " | " + METHOD_STR + ...
      " (" + METRIC_STR1 + ")");

xlabel(AX1); ylabel(AX2); zlabel(AX3);

scatter3_material_and_cluster(X, yMat, idxC1, styles);
centers1 = compute_cluster_centers(X, Xz, idxC1);
plot_cluster_centers(centers1);
view(-75, 30);

nexttile;
hold on; grid on; axis equal;

title(SHAPE + " - " + DATA_TYPE + " | " + METHOD_STR + ...
      " (" + METRIC_STR2 + ")");

xlabel(AX1); ylabel(AX2); zlabel(AX3);

scatter3_material_and_cluster(X, yMat, idxC2, styles);
centers2 = compute_cluster_centers(X, Xz, idxC2);
plot_cluster_centers(centers2);
view(-75, 30);

%% Local functions
function pretty = pretty_field(field)
field = string(field);
switch field
    case "p4_force"
        pretty = "P4 FORCE";
    case "p4_disp"
        pretty = "P4 DISP";
    otherwise
        pretty = upper(field);
end
end

function [xlab, ylab, zlab] = axis_labels(field)
field = string(field);
if contains(field, "force")
    xlab = "F_x"; ylab = "F_y"; zlab = "F_z";
else
    xlab = "D_x"; ylab = "D_y"; zlab = "D_z";
end
end

%input parameters
function idx = cluster_3(X, K, method, metric, p)
if nargin < 5
    p = 3;
end

method = string(lower(method));
metric = string(lower(metric));

switch method
    case "hier"
        idx = hier_cluster_k(X, K, metric, p);
    case "kmeans"
        idx = kmeans_k(X, K, metric, p);
    otherwise
        error('Unknown method: %s (use "hier" or "kmeans")', method);
end
end

% Hierarchical clustering
function idx = hier_cluster_k(X, K, metric, p)
metric = string(lower(metric));
if metric == "manhattan"
    metric = "cityblock";
end

% Distance vector
if metric == "minkowski"
    D = pdist(X, "minkowski", p);
    isEuclideanLike = abs(p-2) < 1e-12;
else
    D = pdist(X, metric);
    isEuclideanLike = (metric == "euclidean");
end

if isEuclideanLike
    linkMethod = "ward";
else
    linkMethod = "average";
end

Z = linkage(D, linkMethod);
idx = cluster(Z, "maxclust", K);
end


% Kmeans
function idx = kmeans_k(X, K, metric, p)
metric = string(lower(metric));
rng(42);

switch metric
    case "euclidean"
        idx = kmeans(X, K, ...
            "Distance","sqeuclidean", ...
            "Replicates",10, ...
            "MaxIter",1000, ...
            "Display","off");

    case "manhattan"
        idx = kmeans(X, K, ...
            "Distance","cityblock", ...
            "Replicates",10, ...
            "MaxIter",1000, ...
            "Display","off");

    case "minkowski"
        if abs(p-2) < 1e-12
            idx = kmeans(X, K, ...
                "Distance","sqeuclidean", ...
                "Replicates",10, ...
                "MaxIter",1000, ...
                "Display","off");
        else
            idx = kmeans_minkowski(X, K, p, 10, 300);
        end

    otherwise
        error('Unknown metric: %s (use "euclidean","manhattan","minkowski")', metric);
end
end

%minkowski
function idx = kmeans_minkowski(X, K, p, nRestarts, maxIter)
N = size(X,1);
bestCost = inf;
bestIdx  = [];

for r = 1:nRestarts
    % random initiation
    c = X(randperm(N, K), :);

    idx = ones(N,1);
    for it = 1:maxIter
        % assignment
        D = pdist2(X, c, "minkowski", p);
        [~, newIdx] = min(D, [], 2);

        if all(newIdx == idx)
            break;
        end
        idx = newIdx;

        % update
        for k = 1:K
            sel = (idx == k);
            if any(sel)
                c(k,:) = mean(X(sel,:), 1);
            else
                c(k,:) = X(randi(N), :);
            end
        end
    end

    % cost
    Dfinal = pdist2(X, c, "minkowski", p);
    lin = sub2ind(size(Dfinal), (1:N)', idx);
    cost = sum(Dfinal(lin).^2);
    if cost < bestCost
        bestCost = cost;
        bestIdx  = idx;
    end
end
idx = bestIdx;
end

function scatter3_material_and_cluster(X3, yMat, idxC, styles)
mats = categories(yMat);

clusters = unique(idxC(:))';
clusters = clusters(~isnan(clusters));
K = numel(clusters);

clusterMarkers = {'o','s','^','d','v','>','<','p'};
if K > numel(clusterMarkers)
    error('Too many clusters (%d). Add more markers in clusterMarkers.', K);
end

for ii = 1:K
    c  = clusters(ii);
    mk = clusterMarkers{ii};

    for m = 1:numel(mats)
        mat = mats{m};
        st  = styles.(mat);
        sel = (idxC == c) & (yMat == mat);

        if any(sel)
            scatter3(X3(sel,1), X3(sel,2), X3(sel,3), 45, ...
                'Marker', mk, ...
                'MarkerFaceColor', st.color, ...
                'MarkerEdgeColor', st.color);
            hold on;
        end
    end
end

% make sure that legends for shapes and materials are corresponding
hMat = gobjects(numel(mats),1);
for m = 1:numel(mats)
    st = styles.(mats{m});
    hMat(m) = scatter3(NaN,NaN,NaN, 60, ...
        'Marker','o', ...
        'MarkerFaceColor', st.color, ...
        'MarkerEdgeColor', st.color);
end

hClu = gobjects(K,1);
for ii = 1:K
    mk = clusterMarkers{ii};
    hClu(ii) = scatter3(NaN,NaN,NaN, 60, ...
        'Marker', mk, ...
        'MarkerFaceColor',[0 0 0], ...
        'MarkerEdgeColor',[0 0 0]);
end

matNames = string(mats(:));
cluNames = string(compose("Cluster %d", 1:K));
cluNames = cluNames(:);

legend([hMat; hClu], [matNames; cluNames], ...
    'Location','northeast', ...
    'Box','on');

end

function centers = compute_cluster_centers(X_raw, Xz, idxC)
idxC = idxC(:);
clusters = unique(idxC(~isnan(idxC)));
K = numel(clusters);
mu  = mean(X_raw, 1);
sig = std(X_raw, 0, 1);
sig(sig == 0) = 1;
centers = nan(K, 3);

for i = 1:K
    c = clusters(i);
    sel = (idxC == c);
    if any(sel)
        cz = mean(Xz(sel, :), 1); % center in z space
        centers(i, :) = cz .* sig + mu; % back to raw space
    end
end
end

function plot_cluster_centers(centers)
hold on;
h = scatter3(centers(:,1), centers(:,2), centers(:,3), ...
    200, '*', 'LineWidth', 2, 'MarkerEdgeColor', [0 0 0], 'DisplayName','Cluster centers');
h.Annotation.LegendInformation.IconDisplayStyle = 'off';
end


