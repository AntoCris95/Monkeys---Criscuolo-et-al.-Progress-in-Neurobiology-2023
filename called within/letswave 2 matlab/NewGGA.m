

%% Create Grand Grand Averages of main conditions from GA data

% This performs Grand-Grand-Average for both ERP and TFR data and 
% delivers the Main Events of interest: STD ? DEV * Strong ? Weak. 


% Created in March 2020
% Written by Antonio Criscuolo


function NewGGA(subj, ERPTFR, datatype, BSLcorr)

% Set up

if nargin < 1
    subj = input('Subject number?');
    ERPTFR= input('ERP (1) or TFR (2) analysis?');
    datatype= input('Are these simple (0) or complex data (1)?');
    BSLcorr= input('Are these BSL corrected data (1), mean corrected (2) or nocorr (0)?');
end


datadir = getSubjDir(subj);

if ERPTFR == 2

    if BSLcorr == 1
        outdir= fullfile(datadir.subj, 'TFR', 'BSLcorr', 'Results');
    elseif BSLcorr == 2
        outdir= fullfile(datadir.subj, 'TFR', 'meancorr', 'Results');
    else
        outdir= fullfile(datadir.subj, 'TFR', 'nocorr', 'Results');
    end
        
    lwdata= load(fullfile(datadir.main, 'TFRheader.mat'));
else

    if BSLcorr == 1
        outdir= fullfile(datadir.subj, 'ERP', 'BSLcorr', 'Results');
    elseif BSLcorr == 2
        outdir= fullfile(datadir.subj, 'ERP', 'meancorr', 'Results');
    else
        outdir= fullfile(datadir.subj, 'ERP', 'nocorr', 'Results');
    end
    
    lwdata= load(fullfile(datadir.main, 'ERPheader.mat'));
end

if datatype
    files = dir(fullfile(outdir, 'complex GA*.mat'));
    Pos= 3;
else
    files = dir(fullfile(outdir, 'GA *.mat'));
    Pos= 2;
end


MainCond= {'STD', 'STDs', 'STDw', 'DEV', 'DEVs', 'DEVw', ...
    '1STDAfterDEV', '1STDsAfterDEV', '1STDwAfterDEV', 'STDsAfterDEV', 'STDwAfterDEV'};

%% Get EventCodes and import Data

disp('Preparing data for GGA')

Ndatasets= size(files,1);

Data= []; % Here we import Data
EventCode= []; % Here will import list and order of event codes
EventName= []; % Helps us taking out string name

for l= 1:Ndatasets
    EventName= strsplit(files(l).name, ' '); EventCodes{l}= EventName{Pos};
    
    codex= string(EventCodes{l}); codex= strsplit(codex, '.');
    EventCode{l}= codex(1);
    
    load(fullfile(outdir, files(l).name));
    Data= vertcat(Data,data);
end


%% Here we go

for i= 1:length(MainCond)
    
    indi= [];
    
    if i == 1
        
        GAEvents= {'31', '41', '51', '61', '71', '81', ...
            '91', '101', '111', '121', '131'}; %'121' is noisy
        
%         GAEvents= {'51', '61', '71', '81', ...
%             '91', '101', '111', '121', '131'}; %'121' is noisy
        
    elseif i == 2
        
        GAEvents= {'31', '51', '71', '91', '111', '131'};

%         GAEvents= {'51', '71', '91', '111', '131'};

    elseif i == 3
        
        GAEvents= {'41', '61', '81', '101','121'}; %'121' is noisy

%         GAEvents= {'61', '81', '101','121'}; %'121' is noisy
        
    elseif i == 4
        
        GAEvents= {'82', '92','102','112'};
        
    elseif i == 5
        
        GAEvents= {'92','112'};
        
    elseif i == 6
        
        GAEvents= {'82','102'};
        
    elseif i == 7
        
        GAEvents= {'913', '1013', '1113', '1213'};
        
    elseif i == 8
        
        GAEvents= {'913', '1113'};
        
    elseif i == 9
        
        GAEvents= {'1013', '1213'};
        
    elseif i == 10
        
        GAEvents= {'1013', '1113', '1133', '1213', '1233', '1333', '1353', '913'};
        
    elseif i == 11
        
        GAEvents= {'1023', '1123', '1223', '1243', '1323', '1343'};

    end
    
    % Go with GGA
    
    for l= 1:length(GAEvents)
        [ind]= find(strcmp(string(EventCode), GAEvents(l)));
        indi(l)= ind;
    end
    
    data= nanmean(Data(indi,:,:,:,:,:),1);
    
    % Simulate header structure
    
    header= lwdata.header;
    
    if ERPTFR== 2 && datatype
        header.name= ['complex GGA ' MainCond{i}];
    else
        header.name= ['GGA ' MainCond{i}];
    end
    
    if ERPTFR == 2, Time= linspace(lwdata.header.xstart, abs(lwdata.header.xstart), size(Data,6));
    else, Time= linspace(lwdata.header.xstart, lwdata.header.xend, size(Data,6));
    end
    
    header.datasize= size(data);
    header.xstep= Time(end) - Time(end-1);
    header.datasize= size(data);
    header.chanlocs(5).labels = 'Pz';
    header.chanlocs(6).labels= 'FC';
    
    % Let's get rid of unnecessary events
    
    if ERPTFR == 2
        
        EventName= strsplit(header.name, ' '); EventName= EventName{2};
        
        header.events= [];
        header.events.code= EventName;
        header.events.latency= 0;
        header.events.epoch= 1;
        
    end
    
    % Save avg data
    
    MatName= [header.name '.mat'];
    lwName= [header.name '.lw6'];
    
    save(fullfile(outdir, MatName), 'data');
    save(fullfile(outdir, lwName), 'header');
    
end


