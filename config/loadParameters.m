function p = loadParameters()
% Centralized parameter loader

p.F = 150;
p.impulse_t = 0.01;
p.diameter = 0.042;
p.mass = 0.073;
p.initial_y = 15;
p.initial_x = 0;
p.initial_z = 0;
p.initial_t = 0;
p.crosswind = 26.04;

p.rho = 1.225;
p.g = 9.81;
p.muo = 1.81e-5;

p.radius = p.diameter/2;
p.area = pi * p.radius^2;

p.theta = deg2rad(-90);
p.phi = deg2rad(0);
end
