function [x_err, y_err, annotatedImg] = detectSeedError(img, detector, showFig)
% Detect seed, compute error from image center, and draw detection
%
% Inputs:
%   img      - input image
%   detector - YOLO / object detector
%   showFig  - true / false (display result)
%
% Outputs:
%   x_err        - horizontal error (meters)
%   y_err        - vertical error (meters)
%   annotatedImg - image with detection overlay

if nargin < 3
    showFig = false;
end

% Run detection
[boxes, ~, labels] = detect(detector, img, 'Threshold', 0.2);
pause(1);
% Default outputs
x_err = 0;
y_err = 0;
annotatedImg = img;

% Find seed
seed_idx = find(strcmp(string(labels), 'seed'));

if isempty(seed_idx)
    if showFig
        figure;
        imshow(img);
        title('No Seed Detected');
    end
    return
end

% Use first detected seed
b = boxes(seed_idx(1), :);

% Seed center
x_obj = b(1) + b(3)/2;
y_obj = b(2) + b(4)/2;

% Image center
x_center = size(img, 2)/2;
y_center = size(img, 1)/2;

% Compute error (scaled to meters)
x_err = (x_obj - x_center) * 5 / 320;
y_err = (-y_obj + y_center) * 5 / 320;

% Annotate bounding box
annotatedImg = insertObjectAnnotation(img, ...
    "rectangle", b, "seed");

% Draw centers
annotatedImg = insertMarker(annotatedImg, ...
    [x_obj, y_obj], 'o', 'Color', 'red', 'Size', 5);

annotatedImg = insertMarker(annotatedImg, ...
    [x_center, y_center], '+', 'Color', 'green', 'Size', 6);

% Display result
if showFig
    figure;
    imshow(annotatedImg);
    title('Seed Detection and Error Visualization');
end
end
