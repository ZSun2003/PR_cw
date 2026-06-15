%% Task A
clear; 
close all; 
clc;
baseDir = fileparts(mfilename('fullpath'));
addpath(baseDir);
dataDir = baseDir;

%% Trajectories (PLA)
cylPLA = load(fullfile(dataDir, 'cylinder_papillarray_single.mat'), 'end_effector_poses');
hexPLA = load(fullfile(dataDir, 'hexagon_papillarray_single.mat'),  'end_effector_poses');

figure('Name','A1 - End Effector Trajectories (PLA)','Color','w');
tiledlayout(1,2,'Padding','compact','TileSpacing','compact');

nexttile;
plot3(cylPLA.end_effector_poses(:,1), cylPLA.end_effector_poses(:,2), cylPLA.end_effector_poses(:,3), 'LineWidth', 1); hold on;
% Mark start point (green) and end point (red)
scatter3(cylPLA.end_effector_poses(1,1), cylPLA.end_effector_poses(1,2), cylPLA.end_effector_poses(1,3), 40, 'MarkerFaceColor', 'g', 'MarkerEdgeColor', 'b', 'LineWidth', 1);
scatter3(cylPLA.end_effector_poses(end,1), cylPLA.end_effector_poses(end,2), cylPLA.end_effector_poses(end,3), 40, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'b', 'LineWidth', 1);
grid on;
axis equal;
xlabel('X');
ylabel('Y');
zlabel('Z');
title('Cylinder (PLA)');

nexttile;
plot3(hexPLA.end_effector_poses(:,1), hexPLA.end_effector_poses(:,2), hexPLA.end_effector_poses(:,3), 'LineWidth', 1); hold on;
% Mark start point (green) and end point (red)
scatter3(hexPLA.end_effector_poses(1,1), hexPLA.end_effector_poses(1,2), hexPLA.end_effector_poses(1,3), 40, 'MarkerFaceColor', 'g', 'MarkerEdgeColor', 'b', 'LineWidth', 1);
scatter3(hexPLA.end_effector_poses(end,1), hexPLA.end_effector_poses(end,2), hexPLA.end_effector_poses(end,3), 40, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'b', 'LineWidth', 1);
grid on;
axis equal;
xlabel('X');
ylabel('Y');
zlabel('Z');
title('Hexagon (PLA)');

%% Find peak indices
if exist(fullfile(dataDir,'extracted_dataset.mat'),'file')
    load(fullfile(dataDir,'extracted_dataset.mat'),'S');
else
    S = cw.cw_build_extracted_dataset(dataDir);
    % Save peaks
    peaks = struct('label',{}, 'shape',{}, 'material',{}, 'peakIdx',{}, 'peakInvFz',{});
    for i = 1:numel(S.objects)
        peaks(i).label     = S.objects(i).label;
        peaks(i).shape     = S.objects(i).shape;
        peaks(i).material  = S.objects(i).material;
        peaks(i).peakIdx   = S.objects(i).peakIdx;
        peaks(i).peakInvFz = S.objects(i).peakInvFz;
    end
    save(fullfile(dataDir,'A2_peaks_indices.mat'), 'peaks');
    save(fullfile(dataDir,'extracted_dataset.mat'), 'S');
end

% Plot peak detection for each object (normal force)
figure('Name','A2 - Peak detection (-Fz peaks)','Color','w');
tiledlayout(3,3,'Padding','compact','TileSpacing','compact');

for i = 1:numel(S.objects)
    nexttile;
    fz = S.objects(i).ft_values(:,3);
    invFz = -fz;
    plot(invFz,'k-','LineWidth',0.75); hold on;
    scatter(S.objects(i).peakIdx, invFz(S.objects(i).peakIdx), 22, 'filled');
    title(strrep(S.objects(i).label,'_','\_'));
    xlabel('Sample index'); ylabel('-Fz');
    grid on;
end

%% P4 FORCE
styles = cw.cw_material_styles();
shapes = {'cylinder','oblong','hexagon'};

figure('Name','A4 - P4 FORCE scatter (all shapes)','Color','w');
tiledlayout(2,3,'Padding','compact','TileSpacing','compact');

for s = 1:numel(shapes)
    shapeName = shapes{s};
    idxShape = strcmp({S.objects.shape}, shapeName);

    nexttile;
    hold on; grid on; axis equal;
    xlabel('F_x'); ylabel('F_y'); zlabel('F_z');
    title(sprintf('Middle papilla (P4) FORCE - %s', shapeName));

    objs = S.objects(idxShape);
    for j = 1:numel(objs)
        mat = objs(j).material;
        st = styles.(mat);
        X = objs(j).p4_force;
        scatter3(X(:,1), X(:,2), X(:,3), 36, 'Marker', st.marker, ...
            'MarkerFaceColor', st.color, 'MarkerEdgeColor', st.color);
    end

    % Only show legend on the rightmost plot
    if s == numel(shapes)
        legend({'PLA','TPU','Rubber'},'Location','bestoutside','FontSize',9);
    end
    view(-75,30);
end

