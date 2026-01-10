%% Intelligent Aerial Seeding System – Main Script
% Author: Ismail Ismail Ibrahim Adam
% Description:
% Orchestrates vision, physics-based trajectory simulation,
% soil classification, ML correction, and visualization.

clc;
clear;
close all;



soil_types = [];

%% ===================== LOAD PARAMETERS =====================
params = loadParameters();
thc=[];
%% ===================== LOAD MODELS =====================
% YOLOX detector (trees & seeds)
data = load('C:\Users\Lenovo\Desktop\Aerial_Seeding_System\trainedDetector.mat');% contains trainedDetector
detector = data.trainedDetector;   
    

% Soil classification CNN
load('C:\Users\Lenovo\Desktop\Aerial_Seeding_System\soil_detect_model.mat');   % contains trainedNet

% ML correction model
load('C:\Users\Lenovo\Desktop\Aerial_Seeding_System\linear_model.mat');       % contains trainedModel1

%% ===================== BACKGROUND IMAGES =====================
backgroundFolder = 'C:\Users\Lenovo\Desktop\Desktop\DRONE\back';
backgroundFiles = dir(fullfile(backgroundFolder,'*.png'));

%% ===================== STORAGE =====================
dx = [];
d_e_x = [];
soil_types = [];
tree_count_all = [];

%% ===================== MAIN LOOP =====================
for k = 1:5

    fprintf('\n--- Iteration %d ---\n', k);

    %% -------- Load random background --------
    bgIdx = randi(length(backgroundFiles));
    bgPath = fullfile(backgroundFolder, backgroundFiles(bgIdx).name);
    background = imread(bgPath);
    background = flipud(background);

    %% -------- Tree detection --------
    [dist_tree, tree_count, img_tree] = detectTrees(background, detector, true);
    tree_count_all(end+1) = tree_count;

    if dist_tree < 1 && dist_tree ~= 0
        disp('Skipped: tree detected closer than 1.5 m');
        continue
    end

    %% -------- Soil classification --------
    soil = classifySoil(background, trainedNet);
    soil_types(end+1) = soil;
    fprintf('Soil type: %s\n', soil);


    %% -------- Trajectory simulation --------
    [x, y, z, v_res, time, ~, ~, ~, is] = simulateTrajectory_fun( ...
        params.F, params.mass, params.impulse_t, ...
        params.theta, params.phi, params.crosswind, ...
        params.initial_x, params.initial_y, params.initial_z, ...
        params.initial_t, params.rho, params.diameter, ...
        params.muo, params.area, params.g);

    x_end = x(is+1);
    z_end = z(is+1);

    %% -------- Penetration depth --------
    soilResistance = 1.5e6; % Pa (adjust per soil type later)
    depth = computePenetration(v_res, params.mass, params.area, soilResistance);
    fprintf('Penetration depth: %.2f cm\n', depth*100);

    %% -------- Overlay trajectory on image --------
    annotatedImg = overlayTrajectory(background, x_end, z_end);

    %% -------- Seed detection & error --------
    [x_err, y_err, img_seed] = detectSeedError(annotatedImg, detector, true);

    fprintf('YOLOX error -> X: %.4f m | Z: %.4f m\n', x_err, y_err);

    dx(end+1) = x_end;
    d_e_x(end+1) = x_err;

    %% -------- ML-based correction --------
    theta_corr = mlCorrection(params.crosswind, x_err, linear_reg_model);
    thc(end+1)=theta_corr;
    params.theta = params.theta+ deg2rad(theta_corr);

end

%% ===================== RESULTS =====================
disp('Simulation completed.');
disp('Final landing X positions:');
disp(dx);

disp('Final vision errors:');
disp(d_e_x);


