function [loglik] = model_m8(parameters,subj)
%%% Unpacking arguments
intercept = parameters(1);

beta_t = parameters(2);

nd_alpha_c_pos = parameters(3);
alpha_c_pos = 1/(1+exp(-nd_alpha_c_pos));

nd_alpha_c_neg = parameters(4);
alpha_c_neg = 1/(1+exp(-nd_alpha_c_neg));

nd_alpha_f_pos = parameters(5);
alpha_f_pos = 1/(1+exp(-nd_alpha_f_pos));

nd_alpha_f_neg = parameters(6);
alpha_f_neg = 1/(1+exp(-nd_alpha_f_neg));

beta_c = parameters(7);

beta_f = parameters(8);

nd_decay_c = parameters(9);
decay_c = 1/(1+exp(-nd_decay_c));

nd_decay_f = parameters(10);
decay_f = 1/(1+exp(-nd_decay_f));

%%% Unpacking data
trial = subj.trial;
features = subj.features;
car = subj.car;
hits = subj.hits;
thresh = subj.log_threshold;

%%% Creating arrays and indexes for values
init_val = 0.5;
array_values_c = zeros(240,4);
array_values_c(1,:) = init_val;
array_values_w_f = zeros(240,3);
array_values_w_f(1,:) = init_val;
array_values_f = zeros(240,4);
array_values_f(1,:) = init_val;
final_array_values_c = zeros(240,1);
final_array_values_f = zeros(240,1);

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

    if r_t == 1
        alpha_c = alpha_c_pos;
        alpha_f = alpha_f_pos;
    else
        alpha_c = alpha_c_neg;
        alpha_f = alpha_f_neg;
    end

    switch s_t
        case "AB+"
            final_array_values_c(T) = v_AB_c;
            final_array_values_f(T) = v_AB_f;
            rpe_c = r_t - v_AB_c;
            rpe_f = r_t - v_AB_f;
            v_AB_c = v_AB_c + alpha_c * rpe_c;
            w_A_f = w_A_f + alpha_f * rpe_f;
            w_B_f = w_B_f + alpha_f * rpe_f;

        case "C+"
            final_array_values_c(T) = v_C_c;
            final_array_values_f(T) = v_C_f;
            rpe_c = r_t - v_C_c;
            rpe_f = r_t - v_C_f;
            v_C_c = v_C_c + alpha_c * rpe_c;
            w_C_f = w_C_f + alpha_f * rpe_f;

        case "AC-"
            final_array_values_c(T) = v_AC_c;
            final_array_values_f(T) = v_AC_f;
            rpe_c = r_t - v_AC_c;
            rpe_f = r_t - v_AC_f;
            v_AC_c = v_AC_c + alpha_c * rpe_c;
            w_A_f = w_A_f + alpha_f * rpe_f;
            w_C_f = w_C_f + alpha_f * rpe_f;

        case "B-"
            final_array_values_c(T) = v_B_c;
            final_array_values_f(T) = v_B_f;
            rpe_c = r_t - v_B_c;
            rpe_f = r_t - v_B_f;
            v_B_c = v_B_c + alpha_c * rpe_c;
            w_B_f = w_B_f + alpha_f * rpe_f;
    end

    v_AB_c = v_AB_c + decay_c * (init_val - v_AB_c);
    v_C_c = v_C_c + decay_c * (init_val - v_C_c);
    v_AC_c = v_AC_c + decay_c * (init_val - v_AC_c);
    v_B_c = v_B_c + decay_c * (init_val - v_B_c);

    w_A_f = w_A_f + decay_f * (init_val - w_A_f);
    w_B_f = w_B_f + decay_f * (init_val - w_B_f);
    w_C_f = w_C_f + decay_f * (init_val - w_C_f);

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
final_array_values_c = final_array_values_c(car==1);
final_array_values_f = final_array_values_f(car==1);

final_array_values_c = zscore(final_array_values_c);
final_array_values_f = zscore(final_array_values_f);
thresh = zscore(thresh);

%%% Calculating log-likelihood
ys = hits;
xs_c = final_array_values_c;
xs_f = final_array_values_f;
xs_t = thresh;
log_ps = zeros(length(ys),1);
for T=1:length(ys)
    y = ys(T);
    x_c = xs_c(T);
    x_f = xs_f(T);
    x_t = xs_t(T);
    p = 1/(1+(exp(-(intercept + beta_t*x_t + beta_c*x_c + beta_f*x_f))));
    if y == 1
        p_calc = p;
    else
        p_calc = 1-p;
    end
    log_ps(T) = log(p_calc+eps);
end

loglik = sum(log_ps);