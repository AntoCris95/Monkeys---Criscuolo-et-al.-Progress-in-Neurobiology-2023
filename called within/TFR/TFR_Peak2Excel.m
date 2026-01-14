
function TFR_Peak2Excel(subj, BSLcorr, FQOI)

%% Write ERP Peak Matrix for Main Events into Excel file

if nargin < 3
    subj = input('Subject number?');
    BSLcorr= input('Use BSL-corrected data? 0= No, 1= Yes');
    FQOI = input('Which frequency-band? ''lowbeta'', ''muband''?');
end

% Set up folders

datadir = getSubjDir(subj);

if BSLcorr == 1
    outdir= fullfile(datadir.subj, 'TFR', 'BSLcorr');
else
    outdir= fullfile(datadir.subj, 'TFR', 'meancorr');
end

lwdata= load(fullfile(datadir.main, 'TFRheader.mat'));
fileName= fullfile(outdir, 'Results', 'TFR Peaks_MainEvents.mat');
saveName= fullfile(outdir, 'Results', 'TFR Peaks_MainEvents.xlsx');


% Load in Matrix

load(fileName)

MainEvents= {'STD', 'STDs', 'STDw', 'DEV', 'DEVs', 'DEVw'};

for ee = 1:length(MainEvents)
    
    AvgPeak.ERD(1,ee)= nanmean(nanmean(nanmean(Peak.ERD.(FQOI).(MainEvents{ee}))));
    AvgPeak.ERD(2,ee)= Peak.ERD.(FQOI).([MainEvents{ee} 'Latency']);
    
    AvgPeak.ERS(1,ee)= nanmean(nanmean(nanmean(Peak.ERS.(FQOI).(MainEvents{ee}))));
    AvgPeak.ERS(2,ee)= Peak.ERS.(FQOI).([MainEvents{ee} 'Latency']);
    
end

AvgPeak = struct2table(AvgPeak)

% Save
writetable(AvgPeak, saveName)

