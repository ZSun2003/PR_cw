%% Task D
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

% Extract the two classes (Oblong TPU vs Rubber), using P4 DISPLACEMENT
X_tpu = get_object_data(S, 'oblong', 'TPU',    'p4_disp');
X_rub = get_object_data(S, 'oblong', 'Rubber', 'p4_disp'); 
X = [X_tpu; X_rub];
y = [repmat("TPU", size(X_tpu,1), 1); repmat("Rubber", size(X_rub,1), 1)];
y = categorical(y, {'TPU','Rubber'});

%% 3D displacement scatter
figure('Name','D1b - 3D scatter (Oblong TPU vs Rubber) - P4 DISPLACEMENT','Color','w');
hold on; 
grid on; 
axis equal;
title('Oblong: P4 DISPLACEMENT (TPU vs Rubber)');
xlabel('D_x'); ylabel('D_y'); zlabel('D_z');
hScat = cw.cw_scatter3_by_material(X, y, styles);
legend(hScat, string(categories(y)), 'Location','northeast','FontSize',10);
view(3);

%% LDA on all 2D combinations
pairs = {[1 2], [1 3], [2 3]};
pairNames = {'(D_x, D_y)','(D_x, D_z)','(D_y, D_z)'};

figure('Name','D1c - LDA on all 2D pairs (Oblong TPU vs Rubber)','Color','w');
tiledlayout(1,3,'Padding','compact','TileSpacing','compact');

for i = 1:numel(pairs)
    cols = pairs{i};
    X2 = X(:,cols);
    mdl = fitcdiscr(X2, y, 'DiscrimType','linear');

    % Decision boundary: w'*x + c = 0
    w = mdl.Coeffs(1,2).Linear;
    c = mdl.Coeffs(1,2).Const;

    nexttile;
    hold on;
    grid on;
    title(['LDA ', pairNames{i}]);
    xlabel(sprintf('D_%s', char('x'+(cols(1)-1))));
    ylabel(sprintf('D_%s', char('x'+(cols(2)-1))));
    cw.cw_scatter2_by_material(X2, y, styles);

    % Discrimination line limits
    xmin = min(X2(:,1)); xmax = max(X2(:,1));
    ymin = min(X2(:,2)); ymax = max(X2(:,2));

    % Plot discrimination line
    if abs(w(2)) > 1e-12
        xx = linspace(xmin, xmax, 200);
        yy = -(w(1)*xx + c) / w(2);
        plot(xx, yy, 'k-', 'LineWidth', 2);
    else
        % Vertical line
        x0 = -c / w(1);
        plot([x0 x0], [ymin ymax], 'k-', 'LineWidth', 2);
    end
    axis tight;
    % Only show legend on the rightmost plot
    if i == numel(pairs)
        legend({'TPU','Rubber','Decision boundary'},'Location','bestoutside','FontSize',10);
    end
end

%% LDA on full 3D displacement
mdl3 = fitcdiscr(X, y, 'DiscrimType','linear');
w3 = mdl3.Coeffs(1,2).Linear;
c3 = mdl3.Coeffs(1,2).Const;
% Reduce to 2D
[u1, u2] = make_2d_basis_from_normal(w3);
Z = [X*u1, X*u2];
% w3' * x = ||w3|| * z1  -> boundary: z1 = -c3/||w3||
z1_boundary = -c3 / norm(w3);

figure('Name','D1d-i - 3D LDA reduced to 2D (basis aligned with LDA normal)','Color','w');
hold on;
grid on;
title('Oblong: 3D LDA reduced to 2D (aligned basis) with discrimination line');
xlabel('z_1 (along LDA normal)'); ylabel('z_2 (orthogonal)');
cw.cw_scatter2_by_material(Z, y, styles);

muZ = mean(Z, 1);
z1_line = linspace(min(Z(:,1)), max(Z(:,1)), 200);
z2_line = muZ(2) * ones(size(z1_line));
plot(z1_line, z2_line, 'k--', 'LineWidth', 1.5);
% Discrimination line
plot([z1_boundary z1_boundary], [min(Z(:,2)) max(Z(:,2))], 'k-', 'LineWidth', 2);
legend({'TPU','Rubber','LD direction','Decision boundary'},'Location','northeast','FontSize',10);

% 3D plot with discrimination plane
figure('Name','D1d-ii - 3D LDA discrimination plane (Oblong TPU vs Rubber)','Color','w');
hold on;
grid on;
axis equal;
title('Oblong: 3D LDA discrimination plane');
xlabel('D_x'); ylabel('D_y'); zlabel('D_z');
Scatter3 = cw.cw_scatter3_by_material(X, y, styles);
Plane = plot_discrimination_plane(w3, c3, X);
legend([Scatter3(:).' Plane], {'TPU','Rubber','Discrimination plane'}, 'Location','northeast','FontSize',10);
view(3);

%% Local functions
function X = get_object_data(S, shape, material, fieldName)
shape = char(shape);
material = char(material);
fieldName = char(fieldName);
idx = strcmp({S.objects.shape}, shape) & strcmp({S.objects.material}, material);
obj = S.objects(find(idx, 1, 'first'));
X = obj.(fieldName);
end

function [u1, u2] = make_2d_basis_from_normal(w)
% Build a 2D orthonormal basis
u1 = w(:) / norm(w);
if abs(u1(1)) < 0.9
    v = [1;0;0];
else
    v = [0;1;0];
end
u2 = v - (v' * u1) * u1;
u2 = u2 / norm(u2);
end

function Plane = plot_discrimination_plane(w, c, Xdata)
% Plot the plane w'*x + c = 0
x1 = Xdata(:,1); x2 = Xdata(:,2); x3 = Xdata(:,3);
pad = 0.05;
xmin = min(x1); xmax = max(x1);
ymin = min(x2); ymax = max(x2);
zmin = min(x3); zmax = max(x3);
xmin = xmin - pad*(xmax-xmin); xmax = xmax + pad*(xmax-xmin);
ymin = ymin - pad*(ymax-ymin); ymax = ymax + pad*(ymax-ymin);
zmin = zmin - pad*(zmax-zmin); zmax = zmax + pad*(zmax-zmin);
[~, solveAxis] = max(abs(w));
nGrid = 25;

switch solveAxis
    case 3  % solve for z
        [Xg, Yg] = meshgrid(linspace(xmin,xmax,nGrid), linspace(ymin,ymax,nGrid));
        Zg = -(w(1)*Xg + w(2)*Yg + c) / w(3);
        Plane = surf(Xg, Yg, Zg, 'FaceAlpha',0.2, 'EdgeColor','none');

    case 2  % solve for y
        [Xg, Zg] = meshgrid(linspace(xmin,xmax,nGrid), linspace(zmin,zmax,nGrid));
        Yg = -(w(1)*Xg + w(3)*Zg + c) / w(2);
        Plane = surf(Xg, Yg, Zg, 'FaceAlpha',0.2, 'EdgeColor','none');

    otherwise % solve for x
        [Yg, Zg] = meshgrid(linspace(ymin,ymax,nGrid), linspace(zmin,zmax,nGrid));
        Xg = -(w(2)*Yg + w(3)*Zg + c) / w(1);
        Plane = surf(Xg, Yg, Zg, 'FaceAlpha',0.2, 'EdgeColor','none');
end
uistack(Plane, 'bottom');
end
