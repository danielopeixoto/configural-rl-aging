function [output] = model_configural(sim_subj_idx,alpha,subj)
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
output = array2table(zeros(4,4));
output.Properties.VariableNames = ["sim_subj","features","values","model"];
output.sim_subj = [sim_subj_idx;sim_subj_idx;sim_subj_idx;sim_subj_idx];
output.features = ["AB+";"C+";"AC-";"B-"];
output.values = [mean(array_values_c(:,1));mean(array_values_c(:,2));mean(array_values_c(:,3));mean(array_values_c(:,4))];
output.model = ["configural";"configural";"configural";"configural"];