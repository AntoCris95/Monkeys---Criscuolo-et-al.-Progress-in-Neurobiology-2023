
%% Create GA for event type

% This is the Grand-Average function for both ERP and TFR data. 
% To be used after bsl correction (see above). 
% Output is named ?GA %s? per event code.

% Created in March 2020
% Written by Antonio Criscuolo


function NewGA(subj, ERPTFR, datatype, BSLcorr)

%Set up

if nargin < 1
    subj = input('Subject number?');
    ERPTFR= input('ERP (1) or TFR (2) analysis?');
    datatype= input('Are these simple (0) or complex data (1)?');
    BSLcorr= input('Are these BSL corrected data (1), mean corrected (2) or nocorr (0)?');
end


datadir = getSubjDir(subj);

if ERPTFR == 2
    
    if BSLcorr == 1
        
        outdir= fullfile(datadir.subj, 'TFR', 'BSLcorr');
        
        if datatype == 1
            files = dir(fullfile(outdir, 'blcorr cwtcomplex*.mat'));
        else
            files = dir(fullfile(outdir, 'blcorr fftcwt*.mat'));
        end
        
    elseif BSLcorr == 2
        
        outdir= fullfile(datadir.subj, 'TFR', 'meancorr');
        files = dir(fullfile(outdir, 'avg meancorr*.mat'));
 
    else
        
        outdir= fullfile(datadir.subj, 'TFR', 'nocorr');
        
        if datatype == 1
            files = dir(fullfile(outdir, 'avg nocorr cwtcomplex*.mat'));
        else
            files = dir(fullfile(outdir, 'avg nocorr cwt*.mat'));
        end
        
    end
    
    lwdata= load(fullfile(datadir.main, 'TFRheader.mat'));
    
else
    
    if BSLcorr == 1
        
        outdir= fullfile(datadir.subj, 'ERP', 'BSLcorr');
        files = dir(fullfile(outdir, 'avg blcorr*.mat'));
        
    elseif BSLcorr == 2
    
        outdir= fullfile(datadir.subj, 'ERP', 'meancorr');
        files = dir(fullfile(outdir, 'avg meancorr*.mat'));
    
    else
        
        outdir= fullfile(datadir.subj, 'ERP', 'nocorr');
        files = dir(fullfile(outdir, 'avg nocorr *.mat'));
        
    end
    
    lwdata= load(fullfile(datadir.main, 'ERPheader.mat'));

end


if ~exist(fullfile(outdir, 'Results'))
    mkdir(fullfile(outdir, 'Results'))
end

%% Here we go

disp('Preparing data for GA')

Ndatasets= size(files,1);

Events= {'101', '1013', '102', '1023', '11', '111', '1113', '112', '1123', '1133' ...
    '121', '1213', '1223', '1233', '1243', '131', '1323', '1333', '1343', '1353' ...
    '21', '31', '41', '51', '61', '71', '81', '82', '91', '913', '92'};

EventTypes= length(Events);

% Define position of eventName in the header.name string

EventName= strsplit(files(1).name, ' ');
Pos= find(strcmp(EventName, '101'));

% Get EventCodes

for l= 1:Ndatasets
    EventName= strsplit(files(l).name, ' '); EventCode{l}= EventName{Pos};
end

% Concatenate datasets

for i=1:EventTypes
    
    Data= [];
    
    [ind]= find(strcmp(EventCode, Events{i}));
    
    for l=1:length(ind)
        load(fullfile(outdir, files(ind(l)).name));
        Data= vertcat(Data,data);
    end
    
    clear data
    
    % Calculate mean per event code
    
    data= nanmean(Data,1);
    
    % Simulate header structure
    
    header= lwdata.header;
   
    if ERPTFR == 2 && datatype
        header.name= ['complex GA ' Events{i}];
    else
        header.name= ['GA ' Events{i}];
    end
    
    if ERPTFR == 2, Time= linspace(header.xstart, abs(header.xstart), size(Data,6));
    else, Time= linspace(header.xstart, header.xend, size(Data,6));
    end
    
    header.datasize= size(data);
    header.xstep= Time(end) - Time(end-1);
    header.chanlocs(5).labels = 'Pz';
    header.chanlocs(6).labels= 'FC';
    
    % Let's get rid of unnecessary events
    
    if ERPTFR == 2
        
        header.events= [];
        header.events.code= Events{i};
        header.events.latency= 0;
        header.events.epoch= 1;
        
    end
    
    % Save avg data
    
    MatName= [header.name '.mat'];
    lwName= [header.name '.lw6'];
    
    save(fullfile(outdir, 'Results', MatName), 'data');
    save(fullfile(outdir, 'Results', lwName), 'header');
    
end

