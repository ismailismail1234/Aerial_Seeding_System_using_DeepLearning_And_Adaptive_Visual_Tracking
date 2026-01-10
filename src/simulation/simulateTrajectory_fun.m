function [x_err, y_err] = detectSeedError(img, detector)
% Detect seed and compute pixel error from image center

[boxes, ~, labels] = detect(detector, img, 'Threshold', 0.2);

seed_idx = find(strcmp(string(labels), 'seed'));

x_err = 0;
y_err = 0;

if isempty(seed_idx)
    return
end

b = boxes(seed_idx(1), :);

x_obj = b(1) + b(3)/2;
y_obj = b(2) + b(4)/2;

x_center = size(img, 2)/2;
y_center = size(img, 1)/2;

x_err = (x_obj - x_center) * 5 / 320;
y_err = (-y_obj + y_center) * 5 / 320;
end
