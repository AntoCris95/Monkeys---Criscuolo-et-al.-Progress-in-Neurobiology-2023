

function TFR_Peak2Peak(subj, BSLcorr)

%% Peak-to-Peak Amplitude and Latency

% This function loads in preprocessed (either bsl- or not-bsl-corrected)
% data, and detects peak amplitude and latecy for
% every event of interest in two time-windows corresponding to
% event-related ERD/ERS (pre-/post-stimulus).
% Then, it generates GAs for all Events.
% These info are stored in a Peak matrix which can be later used to generate
% plots and stats.


% Edited in April 2021
% Written by Antonio Criscuolo


if nargin < 1
    subj = input('Subj number?');
    BSLcorr= input('Use BSL-corrected data? 0= No, 1= Yes');
end


% Set up folders

datadir = getSubjDir(subj);

if BSLcorr
    outdir1= fullfile(datadir.subj, 'TFR', 'BSLcorr');
    files1= dir(fullfile(outdir1, 'blcorr *.mat'));
else
    outdir1= fullfile(datadir.subj, 'TFR', 'meancorr');
    files1= dir(fullfile(outdir1, 'meancorr *.mat'));
end

ResultsDir = fullfile(outdir1, 'Results');
lwdata= load(fullfile(datadir.main, 'TFRheader.mat'));
loadName = fullfile(ResultsDir, 'FullData_MAT.mat');
saveName= fullfile(ResultsDir, 'TFR Peaks_MainEvents.mat');

NSubj= datadir.subjN;

%% Load data mat

if ~exist(loadName)
    Pack_TFR_FullData(subj, BSLcorr)
end

%% Find peak, amplitude and latency for time-points of interest

% We focus on two event-related components:
% 1: ERD. Draw a window of +- 100ms
% 2: ERS. Draw a window of +- 100ms

% On these frequency-bands:
% 1. Delta, 1-4Hz;
% 2. Theta, 4-8Hz;
% 3. Alpha, 8-12Hz
% 4. Lowbeta, 12-20Hz
% 5. Beta, 12-25Hz
% 6. Highbeta, 20-25Hz
% 7. Muband, 8-15Hz

FqOI = {'delta', 'theta', 'alpha', 'lowbeta', 'beta', 'highbeta', 'muband'};
CentFq = [2, 6, 10, 16, 19, 22, 12]; % center frequencies
MainEvents= {'STD', 'STDs', 'STDw', 'DEV', 'DEVs', 'DEVw'};

if ~exist(saveName)
    
    disp('Creating a new Peak Matrix for Main Events')
    
    Peak= []; % This will store the matrix
    load(loadName)
    
    fprintf('\nDefining time-windows and proceding to Peaks extraction\n')
    
    Time = STD.alpha.time;
    
    % Loop over frequencies
    % Use dynamic structure fields
    
    for fqs = 1:length(FqOI)
        
        % Define Time frame of interest
        TimePad = round(1/CentFq(fqs),2) / 2; % symmetrical padding proportional to center frequency
        if TimePad > .15 % but not too much
            TimePad = .15;
        end
        
        for ee = 1:length(MainEvents)
            
            Data2Use = eval(MainEvents{ee});
        
        % ERD
        % Find peak
        Event= -.15;
        TOF= [Event-TimePad Event+TimePad]; 
        TimeIndERD= find(Time >= TOF(1) & Time <= TOF(2));
        
        [~,tindi] = max(abs(nanmean(Data2Use.(FqOI{fqs}).nanmean(:,:,:,TimeIndERD))));
        
        % Redefine time
        Event= Time(TimeIndERD(round(mean(mean(tindi)))));
        TOF= [Event-TimePad Event+TimePad]; 
        TimeIndERD= find(Time >= TOF(1) & Time <= TOF(2));
        LatencyERD = Event;
        
        % ERS
        % Find peak
        Event= .1;
        TOF= [Event-TimePad Event+TimePad];
        TimeIndERS= find(Time >= TOF(1) & Time <= TOF(2));
        
        [~,tindi] = max(nanmean(Data2Use.(FqOI{fqs}).nanmean(:,:,:,TimeIndERS)));
        
        % Redefine time
        Event= Time(TimeIndERS(round(mean(mean(tindi)))));
        TOF= [Event-TimePad Event+TimePad]; 
        TimeIndERS= find(Time >= TOF(1) & Time <= TOF(2));
        LatencyERS = Event;
        
        % Create Peak structure
    
        Peak.ERD.(FqOI{fqs}).(MainEvents{ee}) = nanmean(Data2Use.(FqOI{fqs}).nanmean(:,:,:,TimeIndERD),4);
        Peak.ERD.(FqOI{fqs}).([MainEvents{ee} 'Latency']) = LatencyERD;
        
        Peak.ERS.(FqOI{fqs}).(MainEvents{ee}) = nanmean(Data2Use.(FqOI{fqs}).nanmean(:,:,:,TimeIndERS),4);
        Peak.ERS.(FqOI{fqs}).([MainEvents{ee} 'Latency']) = LatencyERS;
        end
    end
    
    

    %% Save Peak structure
    
    fprintf('\nAnd saving!\n')
    
    save(saveName, 'Peak');
    
else
    
    disp('Peak Matrix already exist');
    load(saveName)
    
end

% Write Excel sheet

TFR_Peak2Excel(subj, BSLcorr, 'muband')

%% Plot

% Plot_Peak2Peak_Sequence(Peak)

