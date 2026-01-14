
%% Pipeline for Fourier analyses

% This function uses partially preprocessed data from Preprocess_AC
% then creates two Data structures for the isochronous and random conditions
% containing multiple segments of 20s (Segmentation4FFT_AC).
% Next, it undergoes discrete fourier transform by invoking goFourier_AC,
% creates GA per conditions and plots the data with shaded error bars.


function Data4FFT_AC(subj)


if nargin < 1
    subj= input('Subj number?');
end

% Prepare data

datadir = getSubjDir(subj);
outdir = datadir.subj;
outdir2 = fullfile(outdir, 'FFT');

if ~exist(outdir2)
    mkdir(outdir2)
end

% Set up

FQS = [1 30]; % for fft spectrum

%% Here we go

files = dir(fullfile(outdir, 'but *.mat'));

for ff = 1:length(files)
    
    fprintf('\n Looping over file %d / %d', ff, length(files))
    
    saveName1 = ['ep4FFT ' files(ff).name];
    saveName2 = ['FFT ' saveName1];
    saveName1 = fullfile(outdir2, saveName1);
    saveName2 = fullfile(outdir2, saveName2);
    
%     if ~exist(saveName2)
%         if ~exist(saveName1)
            
            load(fullfile(outdir, files(ff).name));
            
            fprintf('\n Setting up Segmentation for FFT')
            data = Segmentation4FFT_AC(data, datadir, ff);
            save(saveName1, 'data');
            
%         else
%             load(saveName1)
%         end
        
        % Prepare for fft analyses
        
        fprintf('\n Performing FFT')
        data = goFourier_AC(data, FQS, 1:4);
        save(saveName2, 'data');
        
%     end
end

clear data files

% Create GAs

fprintf('\n Preparing GAs')

files1 = dir(fullfile(outdir2, 'FFT *.mat'));

% Load in FFT data

ind = 2; % from the second fq
Data1 = []; % normal
Data2 = []; % mean correction with neighbor freq

for ff = 1:length(files1)
    load(fullfile(outdir2, files1(ff).name));
    Data1(ff,:) = nanmean(data.fft(:,ind:end),1);
    Data2(ff,:) = nanmean(data.fft2(:,ind:end),1);
end


% Compute avg

ISO= [];
try ISO.xaxis = data.xaxis(2:end); catch
ISO.xaxis= data.FqOI(1:size(Data1,2)); end
ISO.nanmean= nanmean(Data1);
ISO.SE= (std(Data1, 'omitnan'))/sqrt(size(Data1,1));
ISO.nanmean2= nanmean(Data2);
ISO.SE2= (std(Data2, 'omitnan'))/sqrt(size(Data2,1));

saveName = fullfile(outdir2, 'GA FFT.mat');

save(saveName, 'ISO');


%% Plot

fprintf('\n Ready for Single-subj Plotting')

figure('Color', 'White'); hold on, box off
n = 1;

for ff = 1:size(Data1, 1)
    try
        subplot(4,6,n); hold on
        plot(ISO.xaxis, Data1(ff,:));
        title(sprintf('FFT Sess%d', n))
        n = n+1;
    end
end

figure('Color', 'White'); hold on, box off
n = 1;

for ff = 1:size(Data2, 1)
    try
        subplot(4,6,n); hold on
        plot(ISO.xaxis, Data2(ff,:));
        title(sprintf('FFT Sess%d fqcorr', n))
        n = n+1;
    end
end

fprintf('\n Ready for GA Plotting')

% Normal

figure('Color', 'White'); hold on, box off
shadedErrorBar(ISO.xaxis, ISO.nanmean, ISO.SE, '-b'); %'lineProps',
title(['GA, FFT ISO'])
a = gca;
a.XAxis.TickValues = 0 : 1 : 30;

% Fq corr
figure('Color', 'White'); hold on, box off
shadedErrorBar(ISO.xaxis, ISO.nanmean2, ISO.SE2, '-b'); %'lineProps',
title('GA, FFT ISO fqcorr')
a = gca;
a.XAxis.TickValues = 0 : 1 : 30;
a.FontSize = 14;
a.FontWeight = 'bold';

xlabel('\fontsize{14} Frequency (Hz)', 'fontweight', 'bold')
ylabel('\fontsize{14} Normalized Amp', 'fontweight', 'bold')


% Save figures

outdir2 = fullfile('C:\Users\p70068941\OneDrive\Work\UM\BAND\Writing\Subjective Rhythmization\Monkeys\Figures', 'NewFFT');
if ~exist(outdir2)
    mkdir(outdir2)
end
saveFigures_AC(outdir2)


