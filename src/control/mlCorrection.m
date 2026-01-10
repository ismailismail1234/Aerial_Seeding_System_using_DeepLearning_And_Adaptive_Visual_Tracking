function theta_corr = mlCorrection(crosswind, x_error, linear_reg_model)
% Predict correction angle using ML regression model



 mo = table(crosswind, x_error , 'VariableNames', {'croswind', 'initial_e_x'});
 theta_corr = linear_reg_model.predictFcn(mo);
 
end
