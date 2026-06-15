%% Task B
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

%% Cylinder, P4 force
shape = 'cylinder';
[X, yMat] = cw.cw_get_shape_material_data(S, shape, 'p4_force');
Xz = zscore(X);
[coeff, score, ~, ~, explained] = pca(Xz);

figure('Name','B1 - PCA (Cylinder, P4 Force) 3D+2D','Color','w');
tiledlayout(1,2,'Padding','compact','TileSpacing','compact');

% 3D
nexttile;
hold on; grid on; axis equal;
title('Cylinder (P4 FORCE) - 3D');
xlabel('F_x (z)'); ylabel('F_y (z)'); zlabel('F_z (z)');
cw.cw_scatter3_by_material(Xz, yMat, styles);

% PC vectors
origin = [0 0 0];
scale = 2.5;
for k = 1:3
    v = coeff(:,k)' * scale;
    plot3([origin(1) v(1)], [origin(2) v(2)], [origin(3) v(3)], 'k-', 'LineWidth', 2);
    text(v(1), v(2), v(3), sprintf('PC%d',k), 'FontWeight','bold');
end
legend({'PLA','TPU','Rubber','PC vectors'},'Location','best');
view(3);

% 2D
nexttile;
hold on; grid on;
title('Cylinder (P4 FORCE) - PCA 2D');
xlabel(sprintf('PC1 score (%.1f%%)', explained(1)));
ylabel(sprintf('PC2 score (%.1f%%)', explained(2)));
cw.cw_scatter2_by_material(score(:,1:2), yMat, styles);
legend({'PLA','TPU','Rubber'},'Location','best');

% 1D
figure('Name','B1c - PCA number lines (Cylinder, P4 Force)','Color','w');
tiledlayout(3,1,'Padding','compact','TileSpacing','compact');

for k = 1:3
    nexttile;
    hold on; 
    grid on;
    title(sprintf('Cylinder (P4 FORCE) - PC%d (%.1f%% variance)', k, explained(k)));
    xlabel(sprintf('PC%d score',k));
    yticks([]);
    h = numberline_by_material(score(:,k), yMat, styles);
    if k == 1 %legend only on the first plot
        legend(h, {'PLA','TPU','Rubber'}, 'Location','best');
    end
end

%% Oblong, P4 force
shape = 'oblong';
[Xo, yMatO] = cw.cw_get_shape_material_data(S, shape, 'p4_force');
Xoz = zscore(Xo);
[coeffO, scoreO, ~, ~, explainedO] = pca(Xoz);

figure('Name','B2 - PCA (Oblong, P4 Force) 3D+2D','Color','w');
tiledlayout(1,2,'Padding','compact','TileSpacing','compact');

% 3D
nexttile;
hold on; grid on; axis equal;
title('Oblong (P4 FORCE) - 3D');
xlabel('F_x (z)'); ylabel('F_y (z)'); zlabel('F_z (z)');
cw.cw_scatter3_by_material(Xoz, yMatO, styles);

% PC vectors
origin = [0 0 0];
scale  = 2.5;
for k = 1:3
    v = coeffO(:,k)' * scale;
    plot3([origin(1) v(1)], [origin(2) v(2)], [origin(3) v(3)], 'k-', 'LineWidth', 2);
    text(v(1), v(2), v(3), sprintf('PC%d',k), 'FontWeight','bold');
end
legend({'PLA','TPU','Rubber','PC vectors'},'Location','best');
view(3);

% 2D
nexttile;
hold on; grid on;
title('Oblong (P4 FORCE) - PCA 2D');
xlabel(sprintf('PC1 score (%.1f%%)', explainedO(1)));
ylabel(sprintf('PC2 score (%.1f%%)', explainedO(2)));
cw.cw_scatter2_by_material(scoreO(:,1:2), yMatO, styles);
legend({'PLA','TPU','Rubber'},'Location','best');

% 1D
figure('Name','B2c - PCA number lines (Oblong, P4 Force)','Color','w');
tiledlayout(3,1,'Padding','compact','TileSpacing','compact');

for k = 1:3
    nexttile;
    hold on; 
    grid on;
    title(sprintf('Oblong (P4 FORCE) - PC%d (%.1f%% variance)', k, explainedO(k)));
    xlabel(sprintf('PC%d score',k));
    yticks([]);
    h = numberline_by_material(scoreO(:,k), yMatO, styles);
    if k == 1 %legend only on the first plot
        legend(h, {'PLA','TPU','Rubber'}, 'Location','best');
    end
end

%% All 9 papillae (27D) FORCE -> 2D PCA
shapes = {'cylinder','oblong','hexagon'};
figure('Name','B3a - PCA 2D (All papillae FORCE) - All shapes','Color','w');
tiledlayout(1,3,'Padding','compact','TileSpacing','compact');

for s = 1:numel(shapes)
    shp = shapes{s};
    [X27, yMat27] = cw.cw_get_shape_material_data(S, shp, 'all_force');
    X27z = zscore(X27);
    [~, score27, ~, ~, explained27] = pca(X27z);

    nexttile;
    hold on; grid on;
    title(sprintf('%s (27D FORCE)', shp));
    xlabel(sprintf('PC1 (%.1f%%)', explained27(1)));
    ylabel(sprintf('PC2 (%.1f%%)', explained27(2)));
    cw.cw_scatter2_by_material(score27(:,1:2), yMat27, styles);
    if s == 1
        legend({'PLA','TPU','Rubber'}, 'Location','best');
    end
end

%% B3b. Scree plots
figure('Name','B3b - Scree plots (All papillae FORCE)','Color','w');
tiledlayout(1,2,'Padding','compact','TileSpacing','compact');

for s = 1:2
    shp = shapes{s};  % cylinder, oblong
    [X27, ~] = cw.cw_get_shape_material_data(S, shp, 'all_force');
    X27z = zscore(X27);
    [~, ~, ~, ~, explained27] = pca(X27z);
    nexttile;
    hold on; grid on;
    plot(explained27, ...
        'o-', ...
        'LineWidth', 1.5, ...
        'Color', [0 0 1]);
    xlabel('Principal component index');
    ylabel('Variance explained (%)');
    title(sprintf('%s (27D FORCE) - Scree plot', shp));
    xlim([1 numel(explained27)]);
    ylim([0 max(explained27)*1.1]);
end

%% Local functions
function h = numberline_by_material(x, yMat, styles)
    hold on;
    mats = categories(yMat);
    offsets = linspace(-0.2, 0.2, numel(mats));  
    h = gobjects(numel(mats),1);
    for i = 1:numel(mats)
        idx = (yMat == mats{i});
        y = offsets(i) * ones(sum(idx),1);
        h(i) = scatter(x(idx), y, ...
            36, ...
            'Marker', styles.(mats{i}).marker, ...
            'MarkerFaceColor', styles.(mats{i}).color, ...
            'MarkerEdgeColor', 'k');
    end
    yticks([]);
    ylim([-0.5 0.5]);
end


