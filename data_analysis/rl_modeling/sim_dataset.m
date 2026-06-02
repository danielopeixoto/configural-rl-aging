function [sim_data] = sim_dataset()

sim_data = {zeros(1)};

for J=1:200
    stimulus_set = [];
    for i=1:6
        abs = zeros(10,2);
        cs = zeros(10,2);
        acs = zeros(10,2);
        bs = zeros(10,2);
        for j=1:7
            abs(j,1) = 1;
            cs(j,1) = 2;
            acs(j,1) = 3;
            bs(j,1) = 4;
        
            abs(j,2) = 1;
            cs(j,2) = 1;
            acs(j,2) = 0;
            bs(j,2) = 0;
        end  
        for j=1:3
            abs(j+7,1) = 1;
            cs(j+7,1) = 2;
            acs(j+7,1) = 3;
            bs(j+7,1) = 4;
        
            abs(j+7,2) = 0;
            cs(j+7,2) = 0;
            acs(j+7,2) = 1;
            bs(j+7,2) = 1;
        end
        block = [abs;cs;acs;bs];   
        ri = randperm(length(block))';
        block = block(ri,:);  
        stimulus_set = [stimulus_set;block];
    end
    
    for k=1:240
        stimulus_set(k,3) = k;
    end
    
    features = ["",""];
    for l=1:240
        if stimulus_set(l,1) == 1
            features(l,1) = "AB+";
        elseif stimulus_set(l,1) == 2
            features(l,1) = "C+";
        elseif stimulus_set(l,1) == 3
            features(l,1) = "AC-";
        elseif stimulus_set(l,1) == 4
            features(l,1) = "B-";
        end
    end
    
    sim_data{J,1} = struct('trial',stimulus_set(:,3),...
                           'features',features(:,1),...
                           'car',stimulus_set(:,2));

end