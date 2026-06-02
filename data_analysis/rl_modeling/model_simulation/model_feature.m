function [output] = model_feature(sim_subj_idx,alpha,subj)
%%% Unpacking data
trial = subj.trial;
features = subj.features;
car = subj.car;

%%% Creating arrays and indexes for values
init_val = 0.5;
array_values_w_f = zeros(240,3);
array_values_w_f(1,:) = init_val;
array_values_f = zeros(240,4);
array_values_f(1,:) = init_val;

%%% Calculating values
for T=1:length(trial)
    r_t = car(T);
    s_t = features(T);
    w_A_f = array_values_w_f(T,1);
    w_B_f = array_values_w_f(T,2);
    w_C_f = array_values_w_f(T,3);
    v_AB_f = array_values_f(T,1);
    v_C_f = array_values_f(T,2);
    v_AC_f = array_values_f(T,3);
    v_B_f = array_values_f(T,4);

    switch s_t
        case "AB+"
            rpe_f = r_t - v_AB_f;
            w_A_f = w_A_f + alpha * rpe_f;
            w_B_f = w_B_f + alpha * rpe_f;

        case "C+"
            rpe_f = r_t - v_C_f;
            w_C_f = w_C_f + alpha * rpe_f;

        case "AC-"
            rpe_f = r_t - v_AC_f;
            w_A_f = w_A_f + alpha * rpe_f;
            w_C_f = w_C_f + alpha * rpe_f;

        case "B-"
            rpe_f = r_t - v_B_f;
            w_B_f = w_B_f + alpha * rpe_f;
    end
    
    v_AB_f = w_A_f + w_B_f;
    v_C_f = w_C_f;
    v_AC_f = w_A_f + w_C_f;
    v_B_f = w_B_f;

    array_values_w_f(T+1,1) = w_A_f;
    array_values_w_f(T+1,2) = w_B_f;
    array_values_w_f(T+1,3) = w_C_f;

    array_values_f(T+1,1) = v_AB_f;
    array_values_f(T+1,2) = v_C_f;
    array_values_f(T+1,3) = v_AC_f;
    array_values_f(T+1,4) = v_B_f;

end

%%% Generating output
output = array2table(zeros(4,4));
output.Properties.VariableNames = ["sim_subj","features","values","model"];
output.sim_subj = [sim_subj_idx;sim_subj_idx;sim_subj_idx;sim_subj_idx];
output.features = ["AB+";"C+";"AC-";"B-"];
output.values = [mean(array_values_f(:,1));mean(array_values_f(:,2));mean(array_values_f(:,3));mean(array_values_f(:,4))];
output.model = ["feature";"feature";"feature";"feature"];