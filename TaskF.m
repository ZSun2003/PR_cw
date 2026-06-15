%% Task F (Revised)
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
rng(0,'twister');

%% Configuration
shape = 'cylinder';
fieldName = 'p4_disp'; % displacement at P4

% use Dx, Dy
dims = [1 2];
k = 3;
nGrid = 250;
dimNames = ["D_x","D_y","D_z"];
xName = dimNames(dims(1));
yName = dimNames(dims(2));

%% Build data
[X3, yMat] = cw.cw_get_shape_material_data(S, shape, fieldName);
X = X3(:,dims);

% Standardise for stable GMM
[Xz, muX, sigX] = zscore(X);

%% F1a - 2D scatter
figure('Name','F1a - 2D displacement scatter','Color','w');
hold on; grid on;
title(sprintf('%s - P4 DISPLACEMENT (%s vs %s) Scatter (z-score)', shape, xName, yName));
xlabel("z(" + xName + ")"); ylabel("z(" + yName + ")");
hMat = cw.cw_scatter2_by_material(Xz, yMat, styles);
legend(hMat, string(categories(yMat)), 'Location','best');

%% F1b - Fit GMM (3 components) and plot contour (z-score space)
gm = fitgmdist(Xz, k, 'Replicates', 20, 'RegularizationValue', 1e-6);
pad1 = 0.05 * range(Xz(:,1));
pad2 = 0.05 * range(Xz(:,2));
z1 = linspace(min(Xz(:,1))-pad1, max(Xz(:,1))+pad1, nGrid);
z2 = linspace(min(Xz(:,2))-pad2, max(Xz(:,2))+pad2, nGrid);
[Zg1, Zg2] = meshgrid(z1, z2);
gridZ = [Zg1(:), Zg2(:)];
Pdf   = reshape(pdf(gm, gridZ), size(Zg1));

figure('Name','F1b - GMM contour (z-score space)','Color','w');
hold on; grid on;
title(sprintf('%s - GMM contour (z-score space)', shape));
xlabel("z(" + xName + ")"); ylabel("z(" + yName + ")");
contour(Zg1, Zg2, Pdf, 20, 'LineWidth', 1);
colorbar;

% overlay z-scored datapoints in the same space
hMatZ = cw.cw_scatter2_by_material(Xz, yMat, styles);
plot(gm.mu(:,1), gm.mu(:,2), 'k*', 'MarkerSize', 12, 'LineWidth', 1.2);
legend([hMatZ; plot(NaN,NaN,'k*')], [string(categories(yMat)); "GMM means"], 'Location','bestoutside');

%% F1c - 3D surface plot (z-score space)
figure('Name','F1c - GMM PDF surface (z-score space)','Color','w');
surf(Zg1, Zg2, Pdf, 'EdgeColor','none');
grid on;
title(sprintf('%s - GMM PDF surface plot(%d components)', shape, k));
xlabel("z(" + xName + ")"); ylabel("z(" + yName + ")"); zlabel('pdf');
view(45, 30);

%% F1d - Hard clusters (marker shape = component, colour = material)
idxHard = cluster(gm, Xz);

figure('Name','F1d - Hard GMM clusters (z-score space)','Color','w');
hold on; grid on;
title(sprintf('%s - Hard GMM component assignment | marker=component, colour=material', shape));
xlabel("z(" + xName + ")"); ylabel("z(" + yName + ")");

scatter2_material_and_cluster(Xz, yMat, idxHard, styles, k);

% Plot cluster centers (GMM means)
hCenter = scatter(gm.mu(:,1), gm.mu(:,2), ...
    200, ... 
    '*', ... 
    'LineWidth', 2, 'MarkerEdgeColor', [0 0 0]);
hCenter.Annotation.LegendInformation.IconDisplayStyle = 'off';

%% Local function
function scatter2_material_and_cluster(X2, yMat, idxC, styles, k)
    clusterMarkers = {'o','s','^','d','v','>','<','p','h'};
    if k > numel(clusterMarkers)
        error('k too large for available markers.');
    end
    mats = categories(yMat);
    clusters = 1:k;

    % actual points
    for c = clusters
        mk = clusterMarkers{c};
        for m = 1:numel(mats)
            mat = mats{m};
            st  = styles.(mat);
            sel = (idxC == c) & (yMat == mat);
            if any(sel)
                scatter(X2(sel,1), X2(sel,2), 55, ...
                    'Marker', mk, ...
                    'MarkerFaceColor', st.color, ...
                    'MarkerEdgeColor', st.color);
                hold on;
            end
        end
    end
    
    hMat = gobjects(numel(mats),1);
    for m = 1:numel(mats)
        st = styles.(mats{m});
        hMat(m) = scatter(NaN,NaN, 70, 'Marker','o', ...
            'MarkerFaceColor', st.color, ...
            'MarkerEdgeColor', st.color);
    end

    hClu = gobjects(k,1);
    for c = clusters
        hClu(c) = scatter(NaN,NaN, 70, 'Marker', clusterMarkers{c}, ...
            'MarkerFaceColor', [0 0 0], ...
            'MarkerEdgeColor', [0 0 0]);
    end

    legend([hMat; hClu], ...
        [string(mats(:)); string(compose("Component %d", clusters(:)))], ...
        'Location','bestoutside');
end
