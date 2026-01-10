function depth = computePenetration(v_res, mass, area, soilResistance)
% Compute penetration depth based on kinetic energy model

depth = 0.5 * mass * v_res^2 / (area * soilResistance);
end
