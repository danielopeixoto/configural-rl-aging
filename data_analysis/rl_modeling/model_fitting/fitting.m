%% Model descriptions

% model_m1 = Mixture (5 params)
% model_m2 = Mixture - 4 alphas (7 params)
% model_m3 = Mixture - 2 decay (7 params)
% model_m4 = Mixture - 4 alphas 2 decay (9 params)
% model_m5 = Mixture Threshold (6 params)
% model_m6 = Mixture Threshold - 4 alphas (8 params)
% model_m7 = Mixture Threshold - 2 decay (8 params)
% model_m8 = Mixture Threshold - 4 alphas 2 decay (10 params)

%% Calculating priors

clear

addpath(fullfile('../cbm-master','codes'));

do_lap('1')

function do_lap(model_str)
    data_ya = load('../data_ya.mat').data_ya;
    data_oa = load('../data_oa.mat').data_oa;
    data_all = {data_ya;data_oa};
    for i=1:2
        switch model_str
            case {'m1'}
                num_param = 5; 
            case {'m5'}
                num_param = 6;    
            case {'m2','m3'}
                num_param = 7;
            case {'m6','m7'}
                num_param = 8;
            case {'m4'}
                num_param = 9;
            case {'m8'}
                num_param = 10;
        end
    
        if i == 1
            group_suffix = 'ya';
        else
            group_suffix = 'oa';
        end

        data = data_all{i};
        model = str2func(append('model_',model_str));
        prior = struct('mean',zeros(num_param,1),'variance',6.25); % note dimension of 'mean'
        fname = append('lap_',model_str,'_',group_suffix,'.mat');
   
        cbm_lap(data,model,prior,fname);
    end
end

%% Fitting model comparisons

clear
addpath(fullfile('../cbm-master','codes'));
models_strings = {'m1','m2','m3','m4','m5','m6','m7','m8'}; % Example; {'m1','m2'}

do_hbi('ya',models_strings)
do_hbi('oa',models_strings)

function do_hbi(age_group,models_strings)
    fname_hbi = append('hbi_',age_group,'_');
    models = cell(1,length(models_strings));
    for i=1:length(models_strings)
        models{i} = str2func(append('model_',models_strings{i}));
        fcbm_maps{i} = append('lap_',models_strings{i},'_',age_group,'.mat'); %#ok<AGROW>
        if i == 1
            fname_hbi = append(fname_hbi,models_strings{i});
        else
            fname_hbi = append(fname_hbi,'v',models_strings{i});
        end
    end
    
    switch age_group
        case 'ya'
            data = load('../data_ya.mat').data_ya;
        case 'oa'
            data = load('../data_oa.mat').data_oa;
    end
    
    tic
    cbm_hbi(data,models,fcbm_maps,fname_hbi);
    toc
end

%% Performing null HBI

data_ya = load('../data_ya.mat').data_ya;
fname_hbi_ya = 'hbi_ya_m1vm2vm3vm4vm5vm6vm7vm8';
cbm_hbi_null(data_ya,fname_hbi_ya);

data_oa = load('../data_oa.mat').data_oa;
fname_hbi_oa = 'hbi_oa_m1vm2vm3vm4vm5vm6vm7vm8';
cbm_hbi_null(data_oa,fname_hbi_oa);

%% Extracting outputs model comparisons

clear

responsibilities = array2table(zeros(1,4));
responsibilities.Properties.VariableNames = ["participant","age_group","model","responsibility"];

for i=1:2
    switch i
        case 1
            data = load('hbi_ya_m1vm2vm3vm4vm5vm6vm7vm8.mat').cbm;
            indexes = load('../data_ya.mat').data_ya;
        case 2
            data = load('hbi_oa_m1vm2vm3vm4vm5vm6vm7vm8.mat').cbm;
            indexes = load('../data_oa.mat').data_oa;
    end
    
    for j=1:length(indexes)
        responsibilities_tmp = array2table(zeros(8,4));
        responsibilities_tmp.Properties.VariableNames = ["participant","age_group","model","responsibility"];

        responsibilities_tmp.participant = repmat(indexes{j}.participant,8,1);
        responsibilities_tmp.age_group = repmat(indexes{j}.age_group,8,1);
        
        responsibilities_tmp.model = (1:8).';
        responsibilities_tmp.responsibility = data.output.responsibility(j,:).';

        responsibilities = [responsibilities;responsibilities_tmp];       
    end
end

responsibilities = responsibilities(2:end,:);

clear i j data indexes responsibilities_tmp

writetable(responsibilities,'responsibilities.csv')

data_ya = load('hbi_ya_m1vm2vm3vm4vm5vm6vm7vm8.mat').cbm;
data_oa = load('hbi_oa_m1vm2vm3vm4vm5vm6vm7vm8.mat').cbm;

model_frequency = array2table(zeros(8,3));
model_frequency.Properties.VariableNames = ["model","YA","OA"]; 
model_frequency.model = (1:8).';
model_frequency.YA = data_ya.output.model_frequency.';
model_frequency.OA = data_oa.output.model_frequency.';
writetable(model_frequency,'model_frequency.csv')

protected_exceedance_prob = array2table(zeros(8,3));
protected_exceedance_prob.Properties.VariableNames = ["model","YA","OA"]; 
protected_exceedance_prob.model = (1:8).';
protected_exceedance_prob.YA = data_ya.output.protected_exceedance_prob.';
protected_exceedance_prob.OA = data_oa.output.protected_exceedance_prob.';
writetable(protected_exceedance_prob,'protected_exceedance_prob.csv')

clear data_ya data_oa

%% Fitting winning model (m5) individually

clear
addpath(fullfile('../cbm-master','codes'));

data_ya = load('../data_ya.mat').data_ya;
data_oa = load('../data_oa.mat').data_oa;
fcbm_map_ya = {'lap_m5_ya.mat'};
fcbm_map_oa = {'lap_m5_oa.mat'};
fname_hbi_ya = 'hbi_ya_m5.mat';
fname_hbi_oa = 'hbi_oa_m5.mat';

cbm_hbi(data_ya,{@model_m5},fcbm_map_ya,fname_hbi_ya)
cbm_hbi(data_oa,{@model_m5},fcbm_map_oa,fname_hbi_oa)

%% Extracting parameters of winning model (m5)

clear

parameters_wm = array2table(zeros(1,8));
parameters_wm.Properties.VariableNames = ["participant","age_group",...
                                          "intercept","beta_t","alpha_c","alpha_f","beta_c","beta_f"];

for i=1:2
    switch i
        case 1
            data = load('hbi_ya_m5.mat').cbm;
            indexes = load('../data_ya.mat').data_ya;
        case 2
            data = load('hbi_oa_m5.mat').cbm;
            indexes = load('../data_oa.mat').data_oa;
    end

    for j=1:length(indexes)
        parameters_wm_tmp = array2table(zeros(1,8));
        parameters_wm_tmp.Properties.VariableNames = ["participant","age_group",...
                                                      "intercept","beta_t","alpha_c","alpha_f","beta_c","beta_f"];
    
        parameters_wm_tmp.participant = indexes{j}.participant;
        parameters_wm_tmp.age_group = indexes{j}.age_group;
        
        parameters_wm_tmp.intercept = data.output.parameters{1}(j,1);
        parameters_wm_tmp.beta_t = data.output.parameters{1}(j,2);
        parameters_wm_tmp.alpha_c = data.output.parameters{1}(j,3);
        parameters_wm_tmp.alpha_f = data.output.parameters{1}(j,4);
        parameters_wm_tmp.beta_c = data.output.parameters{1}(j,5);
        parameters_wm_tmp.beta_f = data.output.parameters{1}(j,6);
        
        parameters_wm = [parameters_wm;parameters_wm_tmp];       
    end
end

parameters_wm = parameters_wm(2:end,:);

parameters_wm.("t_alpha_c") = 1./(1+exp(-parameters_wm.alpha_c));
parameters_wm.("t_alpha_f") = 1./(1+exp(-parameters_wm.alpha_f));
parameters_wm.("z_alpha_diff") = zscore(parameters_wm.t_alpha_c - parameters_wm.t_alpha_f);

clear i j data indexes parameters_wm_tmp

writetable(parameters_wm,'parameters_wm.csv')
