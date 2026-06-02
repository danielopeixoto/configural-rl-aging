function [loglik] = model_m2(parameters,subj)
%%% Unpacking arguments
intercept = parameters(1);

nd_alpha_c = parameters(2);
alpha_c = 1/(1+exp(-nd_alpha_c));

nd_alpha_f = parameters(3);
alpha_f = 1/(1+exp(-nd_alpha_f));

beta_v = parameters(4);

nd_eta = parameters(5);
eta = 1/(1+exp(-nd_eta));

%%% Unpacking data
trial = subj.trial;
features = subj.features;
car = subj.car;
hits = subj.sim_hits;

%%% Creating arrays and indexes for values
init_val = 0.5;
array_values_c = zeros(240,4);
array_values_c(1,:) = init_val;
array_values_w_f = zeros(240,3);
array_values_w_f(1,:) = init_val;
array_values_f = zeros(240,4);
array_values_f(1,:) = init_val;
final_array_values = zeros(240,1);

%%% Calculating values
for T=1:length(trial)
    r_t = car(T);
    s_t = features(T);
    v_AB_c = array_values_c(T,1);
    v_C_c = array_values_c(T,2);
    v_AC_c = array_values_c(T,3);
    v_B_c = array_values_c(T,4);
    w_A_f = array_values_w_f(T,1);
    w_B_f = array_values_w_f(T,2);
    w_C_f = array_values_w_f(T,3);
    v_AB_f = array_values_f(T,1);
    v_C_f = array_values_f(T,2);
    v_AC_f = array_values_f(T,3);
    v_B_f = array_values_f(T,4);

    switch s_t
        case "AB+"
            final_array_values(T) = (eta*v_AB_c) + ((1 - eta) * v_AB_f);
            rpe_c = r_t - v_AB_c;
            rpe_f = r_t - v_AB_f;
            v_AB_c = v_AB_c + alpha_c * rpe_c;
            w_A_f = w_A_f + alpha_f * rpe_f;
            w_B_f = w_B_f + alpha_f * rpe_f;

        case "C+"
            final_array_values(T) = (eta*v_C_c) + ((1 - eta) * v_C_f);
            rpe_c = r_t - v_C_c;
            rpe_f = r_t - v_C_f;
            v_C_c = v_C_c + alpha_c * rpe_c;
            w_C_f = w_C_f + alpha_f * rpe_f;

        case "AC-"
            final_array_values(T) = (eta*v_AC_c) + ((1 - eta) * v_AC_f);
            rpe_c = r_t - v_AC_c;
            rpe_f = r_t - v_AC_f;
            v_AC_c = v_AC_c + alpha_c * rpe_c;
            w_A_f = w_A_f + alpha_f * rpe_f;
            w_C_f = w_C_f + alpha_f * rpe_f;

        case "B-"
            final_array_values(T) = (eta*v_B_c) + ((1 - eta) * v_B_f);
            rpe_c = r_t - v_B_c;
            rpe_f = r_t - v_B_f;
            v_B_c = v_B_c + alpha_c * rpe_c;
            w_B_f = w_B_f + alpha_f * rpe_f;
    end

    v_AB_f = w_A_f + w_B_f;
    v_C_f = w_C_f;
    v_AC_f = w_A_f + w_C_f;
    v_B_f = w_B_f;

    array_values_c(T+1,1) = v_AB_c;
    array_values_c(T+1,2) = v_C_c;
    array_values_c(T+1,3) = v_AC_c;
    array_values_c(T+1,4) = v_B_c;

    array_values_w_f(T+1,1) = w_A_f;
    array_values_w_f(T+1,2) = w_B_f;
    array_values_w_f(T+1,3) = w_C_f;

    array_values_f(T+1,1) = v_AB_f;
    array_values_f(T+1,2) = v_C_f;
    array_values_f(T+1,3) = v_AC_f;
    array_values_f(T+1,4) = v_B_f;

end

%%% Selecting car positive trials and zscoring values
final_array_values = final_array_values(car==1);

final_array_values = zscore(final_array_values);

%%% Calculating log-likelihood
ys = hits;
xs_v = final_array_values;
log_ps = zeros(length(ys),1);
for T=1:length(ys)
    y = ys(T);
    x_v = xs_v(T);
    p = 1/(1+(exp(-(intercept + beta_v*x_v))));
    if y == 1
        p_calc = p;
    else
        p_calc = 1-p;
    end
    log_ps(T) = log(p_calc+eps);
end

loglik = sum(log_ps);