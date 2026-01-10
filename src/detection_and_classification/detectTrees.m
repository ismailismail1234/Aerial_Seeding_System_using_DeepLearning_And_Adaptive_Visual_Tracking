function [dist_tree, tree_count, annotatedImg] = detectTrees(img, detector, showFig)
% Detect trees, compute distance from image center, and draw detections
%
% Inputs:
%   img       - input image (numeric array)
%   detector  - trained object detector
%   showFig   - true / false (display result)
%
% Outputs:
%   dist_tree     - distance to nearest tree (meters)
%   tree_count   - number of detected trees
%   annotatedImg - image with tree bounding boxes

if nargin < 3
    showFig = false;
end

% --------- Safety check ----------
if ~isnumeric(img)
    error('Input img must be a numeric image array.');
end

% --------- Run detection ----------
[boxes, ~, labels] = detect(detector, img, 'Threshold', 0.2);

% Default outputs
annotatedImg = img;
dist_tree = 0;
tree_count = 0;

% --------- Find trees ----------
tree_idx = find(strcmp(string(labels), 'tree'));
tree_count = numel(tree_idx);

% --------- Annotate detections ----------
if ~isempty(tree_idx)
    annotatedImg = insertObjectAnnotation( ...
        img, "rectangle", boxes(tree_idx, :), ...
        repmat("tree", tree_count, 1));
end

% --------- If no trees ----------
if tree_count == 0
    if showFig
        figure;
        imshow(annotatedImg);
        title('No Trees Detected');
    end
    return
end

% --------- Image center ----------
x_center = size(img, 2) / 2;
y_center = size(img, 1) / 2;

% --------- Compute distance for each tree ----------
distances = zeros(1, tree_count);

for i = 1:tree_count
    b = boxes(tree_idx(i), :);

    x_tree = b(1) + b(3)/2;
    y_tree = b(2) + b(4)/2;

    dx = x_tree - x_center;
    dy = -y_tree + y_center;

    % Pixel → meter conversion
    distances(i) = sqrt(dx^2 + dy^2) * 2.5 / 320;
end

% --------- Nearest tree ----------
dist_tree = min(distances);

% --------- Display ----------
if showFig
    figure;
    imshow(annotatedImg);
    title(sprintf('Tree Detection | Count: %d | Nearest: %.2f m', ...
        tree_count, dist_tree));
end
end
