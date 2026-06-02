clear 

addpath(fullfile('..','codes'));
fdata = load('all_data.mat');
data = fdata.data;

%%% Testing dataset

%subj1 = data{1};

%RL_1_parameters = randn(1,2);
%RL_1 = model_RL(RL_1_parameters,subj1);

%RL_2_parameters = [-10,10];
%RL_2 = model_RL(RL_2_parameters,subj1);

%dRL_1_parameters = randn(1,3);
%dRL_1 = model_dualRL(dRL_1_parameters,subj1);

%dRL_2_parameters = [-10,10,10];
%dRL_2 = model_dualRL(dRL_2_parameters,subj1);

%%% Calculating priors

%v = 6.25;
%prior_RL = struct('mean',zeros(2,1),'variance',v); % note dimension of 'mean'
%prior_dualRL = struct('mean',zeros(3,1),'variance',v); % note dimension of 'mean'

%fname_RL = 'dan_lap_RL.mat'; 
%fname_dualRL = 'dan_lap_dualRL.mat';

%cbm_lap(data, @model_RL, prior_RL, fname_RL);
%cbm_lap(data, @model_dualRL, prior_dualRL, fname_dualRL);

%%% Performing HBI

% 1st input: data for all subjects ("data" variable)

% 2nd input: a cell input containing function handle to models
% note that by handle, I mean @ before the name of the function
%models = {@model_RL, @model_dualRL};

% 3rd input: another cell input containing file-address to files saved by cbm_lap
% note that they corresponds to models (so pay attention to the order)
%fcbm_maps = {'dan_lap_RL.mat','dan_lap_dualRL.mat'};

% 4th input: a file address for saving the output
%fname_hbi = 'dan_hbi_RL_dualRL.mat';

%cbm_hbi(data,models,fcbm_maps,fname_hbi);

%%% Visualizing results

% 1st input is the file-address of the file saved by cbm_hbi
fname_hbi = 'dan_hbi_RL_dualRL.mat';

% 2nd input: a cell input containing model names
% note that they corresponds to models (so pay attention to the order)
model_names = {'RL', 'Dual RL'};

% 3rd input: another cell input containing parameter names of the winning model
% note that '\alpha^+' is in the latex format, which generates a latin alpha
param_names = {'\alpha^+','\alpha^-','\beta'};

% 4th input: another cell input containing transformation function associated with each parameter of the winning model
% note that if you use a less usual transformation function, you should pass the handle here (instead of a string)
transform = {'sigmoid','sigmoid','exp'};

cbm_hbi_plot(fname_hbi, model_names, param_names, transform)
% this function creates a model comparison plot (exceednace probability and model frequency) as well as 
% a plot of transformed parameters of the most frequent model.

