clear

opts = detectImportOptions("../data/data_clt.csv");
opts = setvartype(opts,"participant_str","string");
opts = setvartype(opts,"age_group","string");
opts = setvartype(opts,"features","string");
opts.VariableNamingRule = 'preserve';

data = readtable('../data/data_clt.csv',opts);
data_tbt = data(:,["participant_str","age_group","trial","features","car","rew","threshold","rts"]);

clear opts data


%%

data_tbt_ya = data_tbt(data_tbt.age_group=='YA',:);
groups = findgroups(data_tbt_ya.participant_str);
part_list_ya = string(splitapply(@mode,categorical(data_tbt_ya.participant_str),groups));

data_tbt_oa = data_tbt(data_tbt.age_group=='OA',:);
groups = findgroups(data_tbt_oa.participant_str);
part_list_oa = string(splitapply(@mode,categorical(data_tbt_oa.participant_str),groups));

clear groups data_tbt

%%

data_ya = {zeros(length(part_list_ya),1)};

for part_num=1:length(part_list_ya)
    part = part_list_ya(part_num);
    part_data = data_tbt_ya(data_tbt_ya.participant_str==part,:);
    data_ya{part_num,1} = struct('participant',part_data.participant_str(1), ...
                                 'age_group',part_data.age_group(1), ...
                                 'trial',part_data.trial, ...
                                 'features',part_data.features, ...
                                 'car',part_data.car, ...
                                 'log_rts',log(part_data(part_data.car==1,:).rts), ...
                                 'hits',part_data(part_data.car==1,:).rew, ...
                                 'threshold',part_data(part_data.car==1,:).threshold, ...
                                 'log_threshold',log(part_data(part_data.car==1,:).threshold));

end

save('data_ya.mat','data_ya')

clear part part_data part_num data_tbt_ya part_list_ya

%%

data_oa = {zeros(length(part_list_oa),1)};

for part_num=1:length(part_list_oa)
    part = part_list_oa(part_num);
    part_data = data_tbt_oa(data_tbt_oa.participant_str==part,:);
    data_oa{part_num,1} = struct('participant',part_data.participant_str(1), ...
                                 'age_group',part_data.age_group(1), ...
                                 'trial',part_data.trial, ...
                                 'features',part_data.features, ...
                                 'car',part_data.car, ...
                                 'log_rts',log(part_data(part_data.car==1,:).rts), ...
                                 'hits',part_data(part_data.car==1,:).rew, ...
                                 'threshold',part_data(part_data.car==1,:).threshold, ...
                                 'log_threshold',log(part_data(part_data.car==1,:).threshold));

end

save('data_oa.mat','data_oa')

clear part part_data part_num data_tbt_oa part_list_oa

%%

clear

data_oa = load("data_oa.mat").data_oa;
data_ya = load("data_ya.mat").data_ya;
data_all = [data_ya;data_oa];

save('data_all.mat','data_all')

%%

clear

x = load("data_all2.mat").data_all;
y = load("data_all.mat").data_all;

%%

farr = [];
for part=1:390
age_group = rmmissing(x{part,1}.age_group) == rmmissing(y{part,1}.age_group);
trial = rmmissing(x{part,1}.trial) == rmmissing(y{part,1}.trial);
features = rmmissing(x{part,1}.features) == rmmissing(y{part,1}.features);
car = rmmissing(x{part,1}.car) == rmmissing(y{part,1}.car);
log_rts = rmmissing(x{part,1}.log_rts) == rmmissing(y{part,1}.log_rts);
hits = rmmissing(x{part,1}.hits) == rmmissing(y{part,1}.hits);
thresh = rmmissing(x{part,1}.threshold) == rmmissing(y{part,1}.threshold);
log_thresh = rmmissing(x{part,1}.log_threshold) == rmmissing(y{part,1}.log_threshold);

age_group = sum(age_group) == numel(age_group);
trial = sum(trial) == numel(trial);
features = sum(features) == numel(features);
car = sum(car) == numel(car);
log_rts = sum(log_rts) == numel(log_rts);
hits = sum(hits) == numel(hits);
thresh = sum(thresh) == numel(thresh);
log_thresh = sum(log_thresh) == numel(log_thresh);

a = age_group + trial + features + car + log_rts + hits + thresh + log_thresh;

b = a == 8;

farr = [farr;b];

end

sum(farr) == 390

clear a age_group b car farr features hits log_rts log_thresh part thresh trial x y