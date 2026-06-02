function [final_array_values_c] = model_configural_sim(parameters,subj)
%%% Unpacking arguments
alpha_c = parameters;

%%% Unpacking data
trial = subj.trial;
features = subj.features;
car = subj.car;

%%% Creating arrays and indexes for values
init_val = 0.5;
array_values_c = zeros(240,4);
array_values_c(1,:) = init_val;
final_array_values_c = zeros(240,1);

%%% Calculating values
for T=1:length(trial)
    r_t = car(T);
    s_t = features(T);
    v_AB_c = array_values_c(T,1);
    v_C_c = array_values_c(T,2);
    v_AC_c = array_values_c(T,3);
    v_B_c = array_values_c(T,4);
    
    switch s_t
        case "AB+"
            final_array_values_c(T) = v_AB_c;
            rpe_c = r_t - v_AB_c;
            v_AB_c = v_AB_c + alpha_c * rpe_c;
           
        case "C+"
            final_array_values_c(T) = v_C_c;
            rpe_c = r_t - v_C_c;
            v_C_c = v_C_c + alpha_c * rpe_c;

        case "AC-"
            final_array_values_c(T) = v_AC_c;
            rpe_c = r_t - v_AC_c;
            v_AC_c = v_AC_c + alpha_c * rpe_c;
         
        case "B-"
            final_array_values_c(T) = v_B_c;
            rpe_c = r_t - v_B_c;
            v_B_c = v_B_c + alpha_c * rpe_c;
    end

    array_values_c(T+1,1) = v_AB_c;
    array_values_c(T+1,2) = v_C_c;
    array_values_c(T+1,3) = v_AC_c;
    array_values_c(T+1,4) = v_B_c;

end

%%% Selecting car positive trials
final_array_values_c = final_array_values_c(car==1);