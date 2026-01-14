


%% Plot Beta Peaks as stem plots and violin plots

% FQOI = 'lowbeta';
FQOI = 'muband';

% Load-in Peak mat

for ss = 1:2 % 2 monkeys
    
    if ss == 1
        path2load = 'G:\Monkeys\M1\DATAproc\TFR\meancorr\Results\TFR Peaks_MainEvents.mat';
    else
        path2load = 'G:\Monkeys\M3\DATAproc\TFR\meancorr\Results\TFR Peaks_MainEvents.mat';
    end
    
    try
        load(path2load)
    catch
        TFR_Peak2Peak(ss, 0) % (subj, BSLcorr)
        load(path2load)
    end
    
    % Lowbeta
    
    Indi1 = 1:2:8;
    Indi2 = 2:2:8;
    
    datasel1 = [];
    datasel2 = [];
    
    datasel1(1) = squeeze(nanmean(nanmean(nanmean(Peak.ERD.(FQOI).STD(Indi1,:,:)))));
    datasel1(3) = squeeze(nanmean(nanmean(nanmean(Peak.ERS.(FQOI).STD(Indi1,:,:)))));
    
    datasel2(1) = squeeze(nanmean(nanmean(nanmean(Peak.ERD.(FQOI).STD(Indi2,:,:)))));
    datasel2(3) = squeeze(nanmean(nanmean(nanmean(Peak.ERS.(FQOI).STD(Indi2,:,:)))));
    
    datasel1 = [0 0 datasel1 0 0];
    datasel2 = [0 0 datasel2 0 0];
    
    % Stem Plots
    
    Colors = {'b', 'r'};
    
    figure('color', 'white');
%     set(gcf, 'Position', [680 558 370 420]);
    
    stem(datasel1(1:2:end), 'filled', Colors{1}, 'linewidth', 2); hold on
    stem((1:round(length(datasel2)/2))+0.2,datasel2(1:2:end), 'filled', Colors{2}, 'linewidth', 2);
    
    % Take out 0 points
    % Beginning
    stem(datasel1(1), 'filled', '-w', 'linewidth', 2);
    stem(1+0.2,datasel2(1), 'filled', '-w', 'linewidth', 2);
    % End
    stem(4,datasel1(end), 'filled', '-w', 'linewidth', 2);
    stem(4+0.2,datasel2(end), 'filled', '-w', 'linewidth', 2);
    
    % Last touch
    box off
    a = gca; a.XColor = [1 1 1];
    a.FontSize = 14;
    a.FontWeight = 'bold';
    a.YLabel.String = 'Norm %change';
    hline = refline([0,0]);
    hline.Color = 'k';
    h = legend;
    h.String{1} = 'STDs';
    h.String{2} = 'STDw';
    h.String(3:end) = [];
    legend boxoff
    
    
    % Violin plots
    
    % Pre-stim
    
    datasel1 = [];
    datasel2 = [];
    
    datasel1 = squeeze(nanmean(nanmean(Peak.ERD.(FQOI).STD(Indi1,:,:))));
    datasel2 = squeeze(nanmean(nanmean(Peak.ERD.(FQOI).STD(Indi2,:,:))));
    
    figure('color', 'white')
%     set(gcf, 'Position', [680 687 560 291]);
    
    distributionPlot([datasel1,datasel2], 'color', {'b', 'r'})
    title('Pre-')
    set(gca, 'fontsize', 14, 'fontweight', 'bold')
    
    h = gca; h = h.Children(3); % first event
    h2 = gca; h2 = h2.Children(4); % second event
    
    leg = legend([h, h2],{'STDw', 'STDs'});
    leg.AutoUpdate = 'off';
    leg.Box = 'off';
    
    
    % Post-stim
    
    datasel1 = squeeze(nanmean(nanmean(Peak.ERS.(FQOI).STD(Indi1,:,:))));
    datasel2 = squeeze(nanmean(nanmean(Peak.ERS.(FQOI).STD(Indi2,:,:))));
    
    figure('color', 'white')
%     set(gcf, 'Position', [680 687 560 291]);
    
    distributionPlot([datasel1,datasel2], 'color', {'b', 'r'})
    title('Post-')
    set(gca, 'fontsize', 14, 'fontweight', 'bold')
    
    h = gca; h = h.Children(3); % first event
    h2 = gca; h2 = h2.Children(4); % second event
    
    leg = legend([h, h2],{'STDw', 'STDs'});
    leg.AutoUpdate = 'off';
    leg.Box = 'off';
    
end


%% FFT plot

for ss = 2 % 2 monkeys
    
    if ss == 1
        path2load = 'E:\DATA\Monkeys\M1\DATAproc\FFT\GA FFT.mat';
    else
        path2load = 'E:\DATA\Monkeys\M3\DATAproc\FFT\GA FFT.mat';
    end
    load(path2load)
    
    FqOI = [.5 7];
    FqInd = find(ISO.xaxis >= FqOI(1) & ISO.xaxis <= FqOI(2));
    
    figure('Color', 'White'); hold on, box off
    set(gcf,  'Position', [680 558 419 420]);
    
    shadedErrorBar(ISO.xaxis(FqInd), ISO.nanmean2(FqInd), ISO.SE2(FqInd), '-b'); %'lineProps',
    title(['GA, FFT ISO fqcorr'])
    
    a = gca;
    a.XAxis.TickValues = 0 : 1 : FqOI(2);
    a.FontSize = 14;
    a.FontWeight = 'bold';
    
    xlabel('\fontsize{14} Frequency (Hz)', 'fontweight', 'bold')
    ylabel('\fontsize{14} Power', 'fontweight', 'bold')
    
    
    % And non fq-corr
    
    FqOI = [.5 7];
    FqInd = find(ISO.xaxis >= FqOI(1) & ISO.xaxis <= FqOI(2));
    
    figure('Color', 'White'); hold on, box off
    set(gcf,  'Position', [680 558 419 420]);
    
    shadedErrorBar(ISO.xaxis(FqInd), ISO.nanmean(FqInd), ISO.SE(FqInd), '-b')
    
    a = gca;
    a.XAxis.TickValues = 0 : 1 : FqOI(2);
    a.FontSize = 14;
    a.FontWeight = 'bold';
    
    xlabel('\fontsize{14} Frequency (Hz)', 'fontweight', 'bold')
    ylabel('\fontsize{14} Power ', 'fontweight', 'bold')
    
end


%% Beat modelling, predictors

Labels = {'Binary Beat', 'Triple Beat', 'Constant term'};

X(1,:) = ones([1,8]); X(2:2:end) = -1;
Y = ones([1,8])*-.5; Y(1:3:end) = 1;
X(2,:) = Y;
Y = ones([1,8]);
X(3,:) = Y;

figure('color', 'white');

for tt = 1:3
    subplot(1,3,tt)
    plot(X(tt,:), 'k', 'linewidth', 2); box off
    title(Labels{tt})
    set(gca, 'ylim', [-2 2], 'xcolor', [1 1 1], 'fontweight', 'bold', 'fontsize', 12)
end


    
    
