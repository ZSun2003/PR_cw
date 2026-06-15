classdef cw
%some functions used in all tasks
    methods (Static)
        %% style
        function styles = cw_material_styles()
            styles = struct();
            styles.PLA.color    = [0 0 1];
            styles.PLA.marker   = 'o';
            styles.TPU.color    = [1 0 0];
            styles.TPU.marker   = 's';
            styles.Rubber.color = [0 1 0];
            styles.Rubber.marker= '^';
        end

        %% Data loading
        function S = cw_build_extracted_dataset(dataDir)
            if nargin < 1 || isempty(dataDir)
                dataDir = fileparts(mfilename('fullpath'));
            end
        
            objList = cw.cw_object_list();
            p4cols = 13:15; % central papilla (P4)
            expectedContacts = 21; % dataset design
        
            S = struct();
            S.meta.createdOn = datetime("now");
            S.meta.dataDir = dataDir;
            S.meta.p4cols = p4cols;
            S.meta.expectedContacts = expectedContacts;
            S.objects = repmat(struct(), 1, numel(objList));
        
            for i = 1:numel(objList)
                fname = fullfile(dataDir, objList(i).file);
                if exist(fname,'file') ~= 2
                    error('Data file not found: %s\nMake sure .m and .mat files are in the same folder.', fname);
                end
        
                D = load(fname, 'end_effector_poses','ft_values', ...
                    'sensor_matrices_force','sensor_matrices_displacement');
        
                invFz = -D.ft_values(:,3);
        
                [peakIdx, peakVals] = cw.cw_find_contact_peaks(invFz, expectedContacts);
        
                S.objects(i).shape    = objList(i).shape;
                S.objects(i).material = objList(i).material;
                S.objects(i).file     = objList(i).file;
                S.objects(i).label    = objList(i).label;
        
                S.objects(i).ft_values          = D.ft_values;
                S.objects(i).end_effector_poses = D.end_effector_poses;
        
                % Peaks
                S.objects(i).peakIdx   = peakIdx(:);
                S.objects(i).peakInvFz = peakVals(:);
        
                % Extract central papilla P4 at peak indices
                S.objects(i).p4_force = D.sensor_matrices_force(peakIdx, p4cols);
                S.objects(i).p4_disp  = D.sensor_matrices_displacement(peakIdx, p4cols);
        
                % Extract all papillae (27D) at peak indices
                S.objects(i).all_force = D.sensor_matrices_force(peakIdx, :);
                S.objects(i).all_disp  = D.sensor_matrices_displacement(peakIdx, :);
        
                S.objects(i).ft_peak = D.ft_values(peakIdx, :);
                S.objects(i).ee_peak = D.end_effector_poses(peakIdx, :);
            end
        end

        %% Access to data for a shape (3 materials)
        function [X, yMat] = cw_get_shape_material_data(S, shape, fieldName)
            shape = char(shape);
            fieldName = char(fieldName);
            idxShape = strcmp({S.objects.shape}, shape);
            objs = S.objects(idxShape);

            X = [];
            y = strings(0,1);
            for i = 1:numel(objs)
                Xi = objs(i).(fieldName);
                X = [X; Xi];
                y = [y; repmat(string(objs(i).material), size(Xi,1), 1)];
            end

            yMat = categorical(y, {'PLA','TPU','Rubber'});
        end

        %% Plotting
        function h = cw_scatter3_by_material(X3, yMat, styles)
            % 3D scatter by material
            mats = categories(yMat);
            h = gobjects(numel(mats), 1);

            for i = 1:numel(mats)
                mat = mats{i};
                st = styles.(mat);
                idx = (yMat == mat);
                h(i) = scatter3(X3(idx,1), X3(idx,2), X3(idx,3), 40, ...
                    'Marker', st.marker, ...
                    'MarkerFaceColor', st.color, ...
                    'MarkerEdgeColor', st.color);
                hold on;
            end
        end

        function h = cw_scatter2_by_material(X2, yMat, styles)
            mats = categories(yMat);
            h = gobjects(numel(mats), 1);
            for i = 1:numel(mats)
                mat = mats{i};
                st = styles.(mat);
                idx = (yMat == mat);
                h(i) = scatter(X2(idx,1), X2(idx,2), 40, ...
                    'Marker', st.marker, ...
                    'MarkerFaceColor', st.color, ...
                    'MarkerEdgeColor', st.color);
                hold on;
            end
        end

    end

    methods (Static, Access=private)
        function objList = cw_object_list()
            % legends follow the same order
            objList = struct( ...
                'shape',    {'cylinder','cylinder','cylinder','oblong','oblong','oblong','hexagon','hexagon','hexagon'}, ...
                'material', {'PLA','TPU','Rubber','PLA','TPU','Rubber','PLA','TPU','Rubber'}, ...
                'file',     {'cylinder_papillarray_single.mat', ...
                             'cylinder_TPU_papillarray_single.mat', ...
                             'cylinder_rubber_papillarray_single.mat', ...
                             'oblong_papillarray_single.mat', ...
                             'oblong_TPU_papillarray_single.mat', ...
                             'oblong_rubber_papillarray_single.mat', ...
                             'hexagon_papillarray_single.mat', ...
                             'hexagon_TPU_papillarray_single.mat', ...
                             'hexagon_rubber_papillarray_single.mat'} );

            for i = 1:numel(objList)
                objList(i).label = sprintf('%s_%s', objList(i).shape, objList(i).material);
            end
        end

        function [peakIdx, peakVals] = cw_find_contact_peaks(invFz, expectedContacts)
            % Peak detection
            N = numel(invFz);
            minDist   = max(1, round((N/expectedContacts) * 0.5)); %avoid the same peak being detected as multiple peaks
            minHeight = 0.1 * max(invFz); %filter noise
            [peakVals, peakIdx] = findpeaks(invFz, ...
                'MinPeakDistance', minDist, ...
                'MinPeakHeight',   minHeight);
        end
    end
end
