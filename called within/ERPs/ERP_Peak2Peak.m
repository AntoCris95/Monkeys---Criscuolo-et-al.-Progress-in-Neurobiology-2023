
function ERP_Peak2Peak(subj, BSLcorr)

%% Peak-to-Peak Amplitude and Latency

% This function loads in preprocessed (either bsl- or not-bsl-corrected;
% and either ERP of TFR) data, and detects peak amplitude and latecy for
% every event of interest in three time-windows corresponding to
% event-related P50, N100 and P200.
% Then, it generates GAs for all Events.
% These info are stored in a Peak matrix which can be later used to generate
% plots and stats.


% Edited in April 2020
% Written by Antonio Criscuolo


if nargin < 1
    subj = input('Subj number?');
    BSLcorr= input('Use BSL-corrected data? 0= No, 1= Yes');
end


% Set up folders

datadir = getSubjDir(subj);

if BSLcorr
    outdir1= fullfile(datadir.subj, 'ERP', 'BSLcorr');
    files1= dir(fullfile(outdir1, 'blcorr *.mat'));
else
    outdir1= fullfile(datadir.subj, 'ERP', 'meancorr');
    files1= dir(fullfile(outdir1, 'meancorr *.mat'));
end

ResultsDir = fullfile(outdir1, 'Results');
lwdata= load(fullfile(datadir.main, 'ERPheader.mat'));
loadName = fullfile(ResultsDir, 'Data_MAT.mat');
saveName= fullfile(ResultsDir, 'ERP Peaks_MainEvents.mat');

NSess= datadir.NSessions;

%% Load data mat

if ~exist(loadName)
    NewReduced_data2Fieldtrip(subj, 1, 1, BSLcorr, 0),
end
load(loadName)

%% Find peak, amplitude and latency for time-points of interest

% We focus on three ERP components:
% 1: P50. Draw a window of +- 25ms
% 2: N100. Draw a window of +- 25ms
% 3: P200. Draw a window of +- 25ms

if ~exist(saveName)
    
    disp('Creating a new Peak Matrix for Main Events')
    
    Peak= []; % This will store the matrix
    
    %% Find peak, amplitude and latency for time-points of interest
    
    % We focus on three ERP components:
    % 1: P50. Draw a window of +- 20ms
    % 2: N100. Draw a window of +- 20ms
    % 3: P200. Draw a window of +- 20ms
    
    % Define Time frame of interest
    
    fprintf('\nDefining time-windows and proceding to Peaks extraction\n')
    
    Time = dummy.time;
    TimePad = 0.06 / 2; % symmetrical padding
    
    % P50
    Event= 0.05;
    TOF= [Event-TimePad Event+TimePad];
    TimeIndP50= find(Time >= TOF(1) & Time <= TOF(2));
    
    % N100
    Event= 0.12;
    TOF= [Event-TimePad Event+TimePad];
    TimeIndN100= find(Time >= TOF(1) & Time <= TOF(2));
    
     % P2
    Event= 0.16;
    TOF= [Event-TimePad Event+TimePad];
    TimeIndP200= find(Time >= TOF(1) & Time <= TOF(2));
    
    
    % Loop over events of interest
    
    Fields = fieldnames(dummy); Fields = Fields(4:end);
    ERPS = {'P50', 'N100', 'P200'};
    
    for erps = 1:length(ERPS)
    for ee = 1:length(Fields)
        FOI = Fields{ee};
        Data = dummy.(FOI);
        TimeIndi = eval(sprintf('TimeInd%s', ERPS{erps}));
    
        [MaxVal, Idx] = max(max(Data(:,1:4,TimeIndi),[],2),[],3);
        Peak.(ERPS{erps}).Amplitude(:,ee) = MaxVal;
        Peak.(ERPS{erps}).Latency(:,ee) = Time(TimeIndi(Idx));
    end
    end
   
    %% Save these 2 structures
    
    fprintf('\nAnd saving!\n')
    
    save(saveName, 'Peak');
    
else
    
    disp('Peak Matrix already exist');
    disp('Loading Peak Matrix');
    load(saveName)
    
end

% Write to Excel
 ERP_Peak2Excel(subj, 1, BSLcorr) % subj, Saveit, BSLcorr)

% Plot event sequence with polynomial fit, so to observe trends
% Plot_ERP_Peak2Peak

