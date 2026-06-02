function [output] = model_configural_maineffect(alpha,subj)
%%% Unpacking data
trial = subj.trial;
features = subj.features;
car = subj.car;

%%% Creating arrays and indexes for values
init_val = 0.5;
array_values_c = zeros(240,4);
array_values_c(1,:) = init_val;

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
            rpe_c = r_t - v_AB_c;
            v_AB_c = v_AB_c + alpha * rpe_c;

        case "C+"
            rpe_c = r_t - v_C_c;
            v_C_c = v_C_c + alpha * rpe_c;

        case "AC-"
            rpe_c = r_t - v_AC_c;
            v_AC_c = v_AC_c + alpha * rpe_c;

        case "B-"
            rpe_c = r_t - v_B_c;
            v_B_c = v_B_c + alpha * rpe_c;
    end

    array_values_c(T+1,1) = v_AB_c;
    array_values_c(T+1,2) = v_C_c;
    array_values_c(T+1,3) = v_AC_c;
    array_values_c(T+1,4) = v_B_c;

end

%%% Generating output
v_AB = mean(array_values_c(:,1));
v_C = mean(array_values_c(:,2));
v_AC = mean(array_values_c(:,3));
v_B = mean(array_values_c(:,4));

target_maineffect = ((v_AB + v_C) - (v_AC + v_B));
nfeat_maineffect = ((v_AB + v_AC) - (v_C + v_B));
output = [target_maineffect,nfeat_maineffect,1,alpha]; % 1 indicates configural model