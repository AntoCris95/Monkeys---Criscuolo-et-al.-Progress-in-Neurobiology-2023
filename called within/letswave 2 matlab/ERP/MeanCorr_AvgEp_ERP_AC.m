

% % Average epochs & apply bsl correction % %

% This function loads in preprocessed and epoched ERP data
% and applies either bsl correction or subtracts mean amplitude or
% expresses data as normalized difference from mean amplitude according to
% what specified.
% Then, it averages epochs. The output is named after the original condition and session.


% Created in March 2020
% Written by Antonio Criscuolo


function MeanCorr_AvgEp_ERP_AC(subj, BSLcorr)


if nargin < 1
    subj= input('Subj number?');
    BSLcorr= input('Apply BSL correction? (1), mean correction (2) or no correction (0)?');
end

datadir = getSubjDir(subj);
outdir= fullfile(datadir.subj, 'ERP');

files = dir(fullfile(outdir, '*.mat')); % Adjust according to the name given to preproc files
lwdata= load(fullfile(datadir.main, 'ERPheader.mat'));
    

if BSLcorr == 1
    outdir2 = fullfile(outdir, 'BSLcorr');
elseif BSLcorr == 2
    outdir2 = fullfile(outdir, 'meancorr');
else
    outdir2 = fullfile(outdir, 'nocorr');
end

if ~exist(outdir2)
    mkdir(outdir2);
end


%% Go with data

header= lwdata.header;
header.chanlocs(end) = [];

for ll= 1:size(files,1)
    
    fprintf('\nFile %d / %d', ll, size(files,1))
    
    load(fullfile(outdir, files(ll).name));
    
    DATA = data; clear data
    
    % Set up ch labels and ROI
    
    Labels = DATA.label;
    Ch= length(Labels);
    indch = 1:4; %chs of interest
    
    % Check Events
    
    TotNEvents = length(DATA.events);
    for ee = 1:TotNEvents
        ALLEvents{ee} = DATA.events(ee).code;
    end
    Events = unique(ALLEvents);
    NEvents = length(Events);
    
    % Loop over the diff conditions
    
    for ee = 1:NEvents
        
        % Set up file names and folders
        
        name = sprintf('%s M%d Sess%d', Events{ee}, subj, ll);
        
        if BSLcorr == 1
            header.name= ['blcorr ' name];
        elseif BSLcorr == 2
            header.name= ['meancorr ' name];
        else
            header.name= ['nocorr ' name];
        end
        
        MatName= [header.name '.mat'];
        lwName= [header.name '.lw6'];
        
        MatName2= ['avg ' header.name '.mat'];
        lwName2= ['avg ' header.name '.lw6'];
        
        if BSLcorr == 1
            saveName= fullfile(outdir, 'BSLcorr', MatName);
            saveHeader= fullfile(outdir, 'BSLcorr', lwName);
            
            saveName2= fullfile(outdir, 'BSLcorr', MatName2);
            saveHeader2= fullfile(outdir, 'BSLcorr', lwName2);
        else
            saveName= fullfile(outdir, 'meancorr', MatName);
            saveHeader= fullfile(outdir, 'meancorr', lwName);
            
            saveName2= fullfile(outdir, 'meancorr', MatName2);
            saveHeader2= fullfile(outdir, 'meancorr', lwName2);
        end
        
        %% Here we go
        
        if ~exist(saveName2)
            if ~exist(saveName)
                
                % Find indices to Event
                ind = find(ismember(ALLEvents, Events{ee}));
                
                % Bring to letswave 6D structure
                
                Fq = 1;

                % Use indices to retrieve data
                for tr = 1:length(ind)
                    data(tr,1:Ch,1,1,1:Fq,:)= DATA.trial{ind(tr)};
                end
                
                % Time vector
                time = DATA.time{1};
                
                % Apply Mean / Baseline correction
                
                bsl_corr= ones(size(data)); % pre-allocate
                    
                if BSLcorr == 1
                    
                    % Define bsl
                    % This for ERP
                    bsl= time <= 0 & time >= -0.2;
                    
                    % Apply bsl correction
                    bsl_trial= nanmean(nanmean(data(:,:,:,:,:,bsl),6)); % bsl across all trials
                    bsl_corr= data - bsl_trial;
                    
                elseif BSLcorr == 2
                    
                    % Demean data
                    bsl= time <= 0.3 & time >= -0.2;
                    
                    MeanPow= nanmean(nanmean(data(:,:,:,:,:,bsl),6));
                    bsl_corr= data - MeanPow;
                    
                end
                    
                data = bsl_corr; clear bsl_corr
                data(:,end+1,:,:,:,:) = nanmean(data(:,indch,:,:,:,:),2);
                
                
                % Adjust header
                
                header.datasize= size(data);
                header.chanlocs(Ch+1:end)= [];
                header.chanlocs(Ch).labels = 'Pz';                
                header.chanlocs(Ch+1).labels = 'FC chan';
                header.xstart = time(1);
                header.xend = time(end);
                header.xstep = 1/DATA.fsample;
                header.source = datadir.subj;
                
                EventCode= Events{ee};
                
                header.events= [];
                header.events.code= EventCode;
                header.events.latency= 0;
                header.events.epoch= 1;
                
                % Save corrected data
                
                save(saveName, 'data');
                save(saveHeader, 'header');
                
                save(fullfile(datadir.main, 'ERPheader.mat'), 'header');
                
            else
                load(saveName);
            end
            
            %% Calculate mean per event
            
            if size(data,1) > 1
                Data(1,:,1,1,1,:)= nanmean(data, 1);
                data = Data;
            end

            header.datasize= size(data);
            header.name = ['avg ' header.name];
            
            % Save avg data
            
            save(saveName2, 'data');
            save(saveHeader2, 'header');
            
            clear data Data
            
        end
    end
end
