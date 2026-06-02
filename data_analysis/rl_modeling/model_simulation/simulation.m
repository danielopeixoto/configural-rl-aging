%% Simulating data

clear

addpath('../');

data_sim = sim_dataset();

values_simulation = [];
for i=1:length(data_sim)
    values_simulation = [values_simulation;model_configural(i,0.1,data_sim{i});model_feature(i,0.1,data_sim{i})];
end

writetable(values_simulation,'values_simulation.csv')

%% 

clear

addpath('../');

data_sim = sim_dataset();

values_maineffects_c = [];
for j=1:1000
    alpha = j/1000;
    values_maineffects_iter_c = [];
    for i=1:length(data_sim)
        values_maineffects_iter_c = [values_maineffects_iter_c;model_configural_maineffect(alpha,data_sim{i})];
    end
    values_maineffects_iter_c = mean(values_maineffects_iter_c);
    values_maineffects_c = [values_maineffects_c;values_maineffects_iter_c];
end

values_maineffects_f = [];
for j=1:1000
    alpha = j/1000;
    values_maineffects_iter_f = [];
    for i=1:length(data_sim)
        values_maineffects_iter_f = [values_maineffects_iter_f;model_feature_maineffect(alpha,data_sim{i})];
    end
    values_maineffects_iter_f = mean(values_maineffects_iter_f);
    values_maineffects_f = [values_maineffects_f;values_maineffects_iter_f];
end

values_maineffects = [values_maineffects_c;values_maineffects_f];

values_maineffects = array2table(values_maineffects);
values_maineffects.Properties.VariableNames = ["target_maineffect","nfeat_maineffect","model","alpha"];

writetable(values_maineffects,'values_maineffects.csv')

%%

clear

addpath('../');

data_sim = sim_dataset();

fdf_c = [];
fdf_f = [];
fdf_as = [];
for i=1:10
    alpha = (i-1)/10;
    fdf_c_tmp = [];
    fdf_f_tmp = [];
    for j=1:length(data_sim)
        fdf_c_tmp = [fdf_c_tmp;mean(model_configural_sim(alpha,data_sim{j}))];
        fdf_f_tmp = [fdf_f_tmp;mean(model_feature_sim(alpha,data_sim{j}))];
    end
    fdf_as = [fdf_as;alpha];
    fdf_c = [fdf_c;mean(fdf_c_tmp)];
    fdf_f = [fdf_f;mean(fdf_f_tmp)];
end

%%

plot(fdf_c)

