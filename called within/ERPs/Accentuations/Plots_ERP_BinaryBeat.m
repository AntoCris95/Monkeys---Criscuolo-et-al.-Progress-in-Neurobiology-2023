


% Created in November 2021
% Written by Antonio Criscuolo


function Plots_ERP_BinaryBeat(subj, BSLcorr)

% Set up

if nargin < 1
    subj = input('Subj number?');
    BSLcorr= input('Use BSL-corrected data? 0= No, 1= Yes');
end

if BSLcorr == 0, disp('Using non-bsl corrected data'),
else disp('Using bsl-corrected data'), end


% Set up folders

datadir = getSubjDir(subj);

if BSLcorr == 1
    outdir= fullfile(datadir.subj, 'ERP', 'BSLcorr');
    lab = 'bslcorr';
else
    outdir= fullfile(datadir.subj, 'ERP', 'meancorr');
    lab = 'meancorr';
end
load(fullfile(datadir.main, 'ERPheader.mat'));
NSess = datadir.NSessions;
Fqs= 1;

saveName = fullfile(outdir, 'Results', 'DEV_Beat.mat');

outdir2 = fullfile('C:\Users\p70068941\OneDrive\Work\UM\BAND\Writing\Subjective Rhythmization\Monkeys\Figures', 'DEVBeat');
if ~exist(outdir2)
    mkdir(outdir2)
end

GroupFile = fullfile(datadir.subj, 'TFR', 'meancorr', 'Results', 'muband RegrModels.mat');
datadir = fullfile(datadir.subj, 'ERP');

% We will focus on DEV tones only

Event = 'DEV';
Labels= {'DEVs', 'DEVw'};
EventCodes = {'82', '92','102','112'};

% Define Time-windows of interest

Time = linspace(header.xstart, header.xend, header.datasize(6));

% ERP
TOF= [-.1 0.35];
TimeInd = find(Time >= TOF(1) & Time <= TOF(2));
TimeERP= Time(TimeInd);

% P50
TOF1= [0.04 0.06];
TimeInd1= find(Time >= TOF1(1) & Time <= TOF1(2));
Time1= Time(TimeInd1);

% N100
TOF2= [0.1 0.12];
TimeInd2= find(Time >= TOF2(1) & Time <= TOF2(2));
Time2= Time(TimeInd2);

% P200
TOF3= [.15 0.17];
TimeInd3= find(Time >= TOF3(1) & Time <= TOF3(2));
Time3= Time(TimeInd3);


%% Plot data accordint to Beat categorization

Beats = {'BinaryBeat', 'TripleBeat', 'CombBeat', 'OtherBeat'};
ERPS = {'P50', 'N100', 'P200'};

files1 = dir(fullfile(datadir, 'but2 *.mat'));
NewOrder = [2,1,4,3];

s = 1;

if exist(GroupFile)
    if ~exist(saveName)
        
        load(GroupFile); % Beat models
        
        for ss = 1:NSess
            try
                SessName = sprintf('Sess%d', s);
                
                % Determine SequenceN for DEV tones
                
                load(fullfile(datadir, files1(ss).name));
                DEV = ERP_DEVPos_AC(data.events);
                
                for ee = 1:length(EventCodes)
                    
                    % get field names from DEV structure
                    FieldName = fieldnames(DEV);
                    FieldName = FieldName{ee};
                    
                    % Load-in ERP data and concatenate 2 sessions
                    files = dir(fullfile(outdir, sprintf('%s %s *.mat',lab,EventCodes{ee})));
                    
                    load(fullfile(outdir, files(ss).name));
                    tempdata = data;
                    
                    % Select trials with Binary beat
                    TrlOI = ismember(DEV.(FieldName),BinaryBeat.(SessName).seqN);
                    
                    % Get ERP amps
                    try
                        DATA{ee}.(SessName).ERP(:,1:length(TimeInd)) = squeeze(tempdata(TrlOI,end,:,:,:,TimeInd));
                    catch
                        DATA{ee}.(SessName).ERP(:,1:length(TimeInd)) = squeeze(tempdata(TrlOI,end,:,:,:,TimeInd))';
                    end
                    DATA{ee}.(SessName).P50 = squeeze(nanmean(tempdata(TrlOI,end,:,:,:,TimeInd1),6));
                    DATA{ee}.(SessName).N100 = squeeze(nanmean(tempdata(TrlOI,end,:,:,:,TimeInd2),6));
                    DATA{ee}.(SessName).P200 = squeeze(nanmean(tempdata(TrlOI,end,:,:,:,TimeInd3),6));
                    
                    DATA{ee}.(SessName).Time = TimeERP;
                    
                    % Select trials with Binary beat or Inverse binary
                    
                    TrlOI1 = find(BinaryBeat.(SessName).Bcoeff > 0); % binary
                    TrlOI2 = find(BinaryBeat.(SessName).Bcoeff < 0); % Inv binary
                    
                    TrlOI1 = ismember(DEV.(FieldName),BinaryBeat.(SessName).seqN(TrlOI1));
                    TrlOI2 = ismember(DEV.(FieldName),BinaryBeat.(SessName).seqN(TrlOI2));
                    
                    % Get Pure and Inv Binary
                    
                    DATA{ee}.(SessName).ERP_PureBinary = nan([length(TrlOI1),length(TimeInd)]);
                    DATA{ee}.(SessName).ERP_InvBinary = nan([length(TrlOI2),length(TimeInd)]);
                    
                    if find(TrlOI1)
                        % Get ERP Amps
                        try
                            DATA{ee}.(SessName).ERP_PureBinary(1:length(find(TrlOI1)),1:length(TimeInd)) = squeeze(tempdata(TrlOI1,end,:,:,:,TimeInd));
                        catch
                            DATA{ee}.(SessName).ERP_PureBinary(1:length(find(TrlOI1)),1:length(TimeInd)) = squeeze(tempdata(TrlOI1,end,:,:,:,TimeInd))';
                        end
                    end
                    % Get ERPS
                    for erps = 1:3
                        txt = [ERPS{erps} '_PureBinary'];
                        DATA{ee}.(SessName).(txt) = nan([length(find(TrlOI1)),1]);
                        if find(TrlOI1)
                            txt2 = sprintf('TimeInd%d', erps);
                            DATA{ee}.(SessName).(txt) = squeeze(nanmean(tempdata(TrlOI1,end,:,:,:,eval(txt2)),6));
                        end
                    end
                    
                    if find(TrlOI2)
                        % Get ERP Amps
                        try
                            DATA{ee}.(SessName).ERP_InvBinary(1:length(find(TrlOI2)),1:length(TimeInd)) = squeeze(tempdata(TrlOI2,end,:,:,:,TimeInd));
                        catch
                            DATA{ee}.(SessName).ERP_InvBinary(1:length(find(TrlOI2)),1:length(TimeInd)) = squeeze(tempdata(TrlOI2,end,:,:,:,TimeInd))';
                        end
                    end
                    % Get ERPS
                    for erps = 1:3
                        txt = [ERPS{erps} '_InvBinary'];
                        DATA{ee}.(SessName).(txt) = nan([length(find(TrlOI2)),1]);
                        if find(TrlOI2)
                            txt2 = sprintf('TimeInd%d', erps);
                            DATA{ee}.(SessName).(txt) = squeeze(nanmean(tempdata(TrlOI2,end,:,:,:,eval(txt2)),6));
                        end
                    end
                    
                end
            
            % Now prepare TwoBinary by combining Pure and Inverse binary
            
            for ee = 1:length(EventCodes) % 4 DEV positions
                
                DATA{ee}.(SessName).ERP_TwoBinary = [DATA{ee}.(SessName).ERP_PureBinary; DATA{NewOrder(ee)}.(SessName).ERP_InvBinary];
                DATA{ee}.(SessName).P50_TwoBinary = [DATA{ee}.(SessName).P50_PureBinary; DATA{NewOrder(ee)}.(SessName).P50_InvBinary];
                DATA{ee}.(SessName).N100_TwoBinary = [DATA{ee}.(SessName).N100_PureBinary; DATA{NewOrder(ee)}.(SessName).N100_InvBinary];
                DATA{ee}.(SessName).P200_TwoBinary = [DATA{ee}.(SessName).P200_PureBinary; DATA{NewOrder(ee)}.(SessName).P200_InvBinary];

            end
            end
            s = s+1; % sessN
        end
        
        save(saveName, 'DATA')
        
        
        %% Preparing for plotting
        
        fprintf('\nPreapring SSess plots')
        
        NSess = length(fieldnames(DATA{1}));
        Colors = {'b', 'c', 'g', 'm'};
        Positions = {'8th', '9th', '10th', '11th'};
        ERPS = {'P50', 'N100', 'P200'};
        
        figure('Color', 'White'); fullScreenFig; hold on % for full ERPs
        figure('Color', 'White'); fullScreenFig; hold on % for full ERPs, metric binary
        figure('Color', 'White'); fullScreenFig; hold on % for full ERPs, inverse binary
        
        
        for ss = 1:NSess
            
            SessName = fieldnames(DATA{1}); SessName = SessName{ss};
            Time = DATA{1}.(SessName).Time;
            
            % Plot ERPs
            for ee= 1:length(DATA) % 4 DEV positions: 8-11
                
                % ALL binary
                figure(1); subplot(4,6,ss); hold on
                set(gcf, 'Name', 'ALLData')
                plot(Time, nanmean(DATA{ee}.(SessName).ERP), 'linewidth', 2)
                title(SessName)
                set(gca, 'fontsize', 14, 'fontweight', 'bold', 'xlim', [-.1 .35])
                legend(Positions); legend boxoff
                
                % Store GAs
                ALLData.ERP(ss,ee,:) = nanmean(DATA{ee}.(SessName).ERP);
                ALLData.P50(ss,ee) = nanmean(DATA{ee}.(SessName).P50);
                ALLData.N100(ss,ee) = nanmean(DATA{ee}.(SessName).N100);
                ALLData.P200(ss,ee) = nanmean(DATA{ee}.(SessName).P200);
                
                % Metric binary
                figure(2); subplot(4,6,ss); hold on
                set(gcf, 'Name', 'Pure Binary')
                plot(Time, nanmean(DATA{ee}.(SessName).ERP_PureBinary), 'linewidth', 2)
                title(SessName)
                set(gca, 'fontsize', 14, 'fontweight', 'bold', 'xlim', [-.1 .35])
                legend(Positions); legend boxoff
                
                % Store GAs
                BinaryData.ERP(ss,ee,:) = nanmean(DATA{ee}.(SessName).ERP_PureBinary);
                BinaryData.P50(ss,ee) = nanmean(DATA{ee}.(SessName).P50_PureBinary);
                BinaryData.N100(ss,ee) = nanmean(DATA{ee}.(SessName).N100_PureBinary);
                BinaryData.P200(ss,ee) = nanmean(DATA{ee}.(SessName).P200_PureBinary);
                
                % Inverse binary
                figure(3); subplot(4,6,ss); hold on
                set(gcf, 'Name', 'Inverse Binary')
                plot(Time, nanmean(DATA{ee}.(SessName).ERP_PureBinary), 'linewidth', 2)
                title(SessName)
                set(gca, 'fontsize', 14, 'fontweight', 'bold', 'xlim', [-.1 .35])
                legend(Positions); legend boxoff
                
                % Store GAs
                InvBinaryData.ERP(ss,ee,:) = nanmean(DATA{ee}.(SessName).ERP_InvBinary);
                InvBinaryData.P50(ss,ee) = nanmean(DATA{ee}.(SessName).P50_InvBinary);
                InvBinaryData.N100(ss,ee) = nanmean(DATA{ee}.(SessName).N100_InvBinary);
                InvBinaryData.P200(ss,ee) = nanmean(DATA{ee}.(SessName).P200_InvBinary);
                
                % Two binary
                figure(4); subplot(4,6,ss); hold on
                set(gcf, 'Name', 'Two Binary')
                plot(Time, nanmean(DATA{ee}.(SessName).ERP_PureBinary), 'linewidth', 2)
                title(SessName)
                set(gca, 'fontsize', 14, 'fontweight', 'bold', 'xlim', [-.1 .35])
                legend(Positions); legend boxoff
                
                % Store GAs
                TwoBinaryData.ERP(ss,ee,:) = nanmean(DATA{ee}.(SessName).ERP_TwoBinary);
                TwoBinaryData.P50(ss,ee) = nanmean(DATA{ee}.(SessName).P50_TwoBinary);
                TwoBinaryData.N100(ss,ee) = nanmean(DATA{ee}.(SessName).N100_TwoBinary);
                TwoBinaryData.P200(ss,ee) = nanmean(DATA{ee}.(SessName).P200_TwoBinary);
                
            end
            
            
            % Plot ODD/EVEN positions
            
            Labels = {'ALLData', 'BinaryData', 'InvBinaryData', 'TwoBinaryData'};
            
            figInd = [5:8];
            
            namefields = fieldnames(DATA{1}.Sess2);
            DataOI = namefields(startsWith(namefields, 'ERP'));
            
            for dd = 1:length(figInd)
                
                EVENpos = [];
                ODDpos = [];
                
                figure(figInd(dd)); fullScreenFig; subplot(4,6,ss); hold on
                set(gcf, 'color', [1 1 1], 'Name', Labels{dd})
                
                EVENpos(:,1:length(Time)) = DATA{1}.(SessName).(DataOI{dd});
                EVENpos = [EVENpos; DATA{3}.(SessName).(DataOI{dd})];
                
                ODDpos(:,1:length(Time)) = DATA{2}.(SessName).(DataOI{dd});
                ODDpos = [ODDpos; DATA{4}.(SessName).(DataOI{dd})];
                
                plot(Time, nanmean(EVENpos), 'linewidth', 2)
                plot(Time, nanmean(ODDpos), 'linewidth', 2)
                title(SessName)
                set(gca, 'fontsize', 14, 'fontweight', 'bold', 'xlim', [-.1 .35])
                legend({'Even', 'Odd'}); legend boxoff
                
            end
        end
        
        
        % Save
        
        save(saveName,'DATA', 'ALLData', 'BinaryData', 'InvBinaryData', 'TwoBinaryData');
        
    else
        load(saveName)
    end
    
    % Plot extracted amplitudes
    
    Time = DATA{1}.Sess2.Time;
    NSess = length(fieldnames(DATA{1}));
    Positions = {'8th', '9th', '10th', '11th'};
    ERPS = {'P50', 'N100', 'P200'};
    
    for ss = 1:NSess
        
        namefields = fieldnames(DATA{1});
        SessName = namefields{ss};
        
        figure('Color', 'White'); fullScreenFig; hold on
        set(gcf, 'name', SessName); N1 = get(gcf, 'number');
        
        figure('Color', 'White'); fullScreenFig; hold on
        set(gcf, 'name', SessName);  N2 = get(gcf, 'number');
        
        figpos = 1;
        figpos2 = 1;
        
        for dd = 1:4 % ALLdata up to two binary 
            
            for pos = 1:3
                
                % Plot 8-11th position
                 namefields = fieldnames(DATA{1}.(SessName));
                txt = namefields(startsWith(namefields, ERPS{pos})); ERPLabel = txt{dd};
                
                figure(N1); subplot(4,4,figpos)
                violinplot_ERP_Binary(DATA, SessName, ERPLabel)
                title(ERPS{pos})
                set(gca, 'fontsize', 14, 'fontweight', 'bold', 'xcolor', [1 1 1])
                
                figpos = figpos+1;
                
                % Plot extracted amplitudes for ODD/EVEN positions
                
                txt = namefields(startsWith(namefields, ERPS{pos})); ERPLabel = txt{dd};
                
                figure(N2); subplot(4,4,figpos2)
                
                try, violinplot_ERPsw_Binary(DATA, SessName, ERPLabel), end
                title(ERPS{pos})
                set(gca, 'fontsize', 14, 'fontweight', 'bold', 'xcolor', [1 1 1])
                
                figpos2 = figpos2+1;
            end
        end
    end
    
    
    
    %% Prepare GA plots
    
    fprintf('\nPreapring GA plots')
    DataOI = {'ALLData', 'BinaryData', 'InvBinaryData', 'TwoBinaryData'};
    
    for dd = 1:length(DataOI) % the above DataOI
        
        Data2Use = eval(DataOI{dd}); Data2Use = Data2Use.ERP;
        
        figure('Color', 'White'); fullScreenFig; hold on
        set(gcf, 'name', DataOI{dd})
        
        Colors = {'-b', '-c', '-g', '-m'};
        
        for ee = 1:size(Data2Use,2)
            
            Data = squeeze(Data2Use(:,ee,:));
            
            data1= [];
            data1.time= Time;
            data1.nanmean= nanmean(Data);
            data1.SE= (std(Data, 'omitnan'))/sqrt(NSess); % maybe ntrials as well in the denominator?
            
            
            % Single plots
            
            shadedErrorBar(data1.time, data1.nanmean, data1.SE, Colors{ee});
            
            hold on; box off;
            
            % Legend
            if ee == 4
                h = gca; h = h.Children(13); % first event
                h2 = gca; h2 = h2.Children(9); % second event
                h3 = gca; h3 = h3.Children(5); % third event
                h4 = gca; h4 = h4.Children(1); % fourth event
                
                leg = legend([h, h2, h3, h4],Positions);
                leg.AutoUpdate = 'off';
                leg.Box = 'off';
                
                % Add lines
                AddLines_AC
                AdjAxes_AC
            end
        end
        
        
        % GA plots for ODD/EVEN positions
        
        figure('Color', 'White'); fullScreenFig; hold on
        set(gcf, 'name', DataOI{dd});
        
        Colors = {'-b', '-r'};
        
        % EVEN
        Data1 = squeeze(nanmean(Data2Use(:,[1,3],:),2));
        
        data1= [];
        data1.time= Time;
        data1.nanmean= nanmean(Data1);
        data1.SE= (std(Data1, 'omitnan'))/sqrt(NSess+2);
        
        % ODD
        Data2 = squeeze(nanmean(Data2Use(:,[2,4],:),2));
        
        data2= [];
        data2.time= Time;
        data2.nanmean= nanmean(Data2);
        data2.SE= (std(Data2, 'omitnan'))/sqrt(NSess+2);
        
        
        % Single plots
        
        shadedErrorBar(data1.time, data1.nanmean, data1.SE, Colors{1});
        hold on; box off;
        shadedErrorBar(data1.time, data2.nanmean, data2.SE, Colors{2});
        
        % Legend
        h = gca; h = h.Children(5); % first event
        h2 = gca; h2 = h2.Children(1); % second event
        
        leg = legend([h, h2],{'Even', 'Odd'});
        leg.AutoUpdate = 'off';
        leg.Box = 'off';
        
        % Add lines
        AddLines_AC
        AdjAxes_AC
        
        % Statistical testing
        
        TimeTest = [.05 .25];
        TimeIndTest = find(data1.time >= TimeTest(1) & data1.time <= TimeTest(2));
        TimeTest = data1.time(TimeIndTest);
        
        alpha = .05;
        
        [H,P,CI,STATS] = ttest(Data1(:,TimeIndTest), Data2(:,TimeIndTest));
        
        % Plot stats
        Stars = nan(size(P));
        Stars(find(P <= alpha)) = 2;
        h3 = plot(TimeTest, Stars, '*k');
        legend([h, h2, h3], {'Even', 'Odd', 'pAdj <.05'});
        
        
        % Plot extracted amplitudes
        
        figure('Color', 'White'); fullScreenFig; hold on % for P50, N100, P200 extracted amps
        set(gcf, 'name', DataOI{dd})
        Colors = {'b', 'c', 'g', 'm'};
        
        clear Data Data1 Data2
        
        Data2Use = eval(DataOI{dd});
        Data{1} = Data2Use.P50; Data{2} = Data2Use.N100; Data{3} = Data2Use.P200;
        
        for pos = 1:3
            
            subplot(1,3,pos)
            distributionPlot(Data{pos}, 'color', Colors);
            legend(Positions); legend boxoff
            title(ERPS{pos})
            set(gca, 'fontsize', 14, 'fontweight', 'bold', 'xcolor', [1 1 1])
            
        end
        
        
        % Plot extracted amplitudes for ODD/EVEN positions
        
        figure('Color', 'White'); fullScreenFig; hold on % for P50, N100, P200 extracted amps
        set(gcf, 'name', DataOI{dd})
        Colors = {'b', 'r'};
        
        clear Data
        Data{1}(:,1) = nanmean(Data2Use.P50(:,[1,3]),2);
        Data{1}(:,2) = nanmean(Data2Use.P50(:,[1,3]+1),2);
        
        Data{2}(:,1) = nanmean(Data2Use.N100(:,[1,3]),2);
        Data{2}(:,2) = nanmean(Data2Use.N100(:,[1,3]+1),2);
        
        Data{3}(:,1) = nanmean(Data2Use.P200(:,[1,3]),2);
        Data{3}(:,2) = nanmean(Data2Use.P200(:,[1,3]+1),2);
        
        for pos = 1:3
            
            subplot(1,3,pos)
            distributionPlot(Data{pos}, 'color', Colors); hold on;
            legend({'Even', 'Odd'}); legend boxoff
            title(ERPS{pos})
            set(gca, 'fontsize', 14, 'fontweight', 'bold', 'xcolor', [1 1 1])
            
            % Stats
            permutations = 1000;
            [p, observeddifference, effectsize, p2Adjust] = permutationTest(Data{pos}(:,1), Data{pos}(:,2), permutations);
            
            % Plot stats
            Stars = nan([1,3]);
            if find(p < alpha)
                Stars(2) = 5;
                plot(1:3, Stars, '*k');
                %                  leg.String{3} = 'pAdj <.05';
                legend({'Even', 'Odd','pAdj <.05'});
            end
            
            clear p observeddifference effectsize p2Adjust Data1 data
            
        end
    end
    
    
    % Average Binary and Inv Binary
    
    fields2use = fieldnames(BinaryData);
    newOrd = [2,1,4,3]; % re-order even-odd positions
    
    TwoBinary.Time = DATA{1}.Sess2.Time;
    TwoBinary.ERP = [BinaryData.ERP; InvBinaryData.ERP(:,newOrd,:)];
    
    for ffs = 2:length(fields2use)
        TwoBinary.(fields2use{ffs}) = [BinaryData.(fields2use{ffs}); InvBinaryData.(fields2use{ffs})(:,newOrd)];
    end
     save(saveName,'DATA', 'ALLData', 'BinaryData', 'InvBinaryData', 'TwoBinary');
    
    % Plot 8-11th positions
    
    figure; fullScreenFig; hold on; box off;
    Colors = {'b', 'c', 'g', 'm'};
    
    NSess = size(TwoBinary.ERP,1);
    
    data2= [];
    data2.time= Time;
    data2.nanmean= squeeze(nanmean(TwoBinary.ERP));
    data2.SE= squeeze((std(TwoBinary.ERP, 'omitnan')))/sqrt(NSess);
    
    
    % Shaded plots
    for tr = 1:size(data2.nanmean,1)
        shadedErrorBar(data2.time, data2.nanmean(tr,:), data2.SE(tr,:), Colors{tr});
    end
    
    % Legend
    
    idx = tr*4; idx = 4:4:idx;
    h = gca; h = h.Children(idx(1)); % first event
    h2 = gca; h2 = h2.Children(idx(2)); % second event
    h3 = gca; h3 = h3.Children(idx(3)); % third event
    h4 = gca; h4 = h4.Children(idx(4)); % fourth event
    
    leg = legend([h, h2, h3, h4], {'8th', '9th', '10th', '11th'}); %{'Even', 'Odd'});
    leg.AutoUpdate = 'off';
    leg.Box = 'off';
    
    title('Average Binary')
    
    AddLines_AC
    AdjAxes_AC
    
    xlabel('\fontsize{14} Time (s)', 'fontweight', 'bold')
    ylabel('\fontsize{14} Amplitude uV', 'fontweight', 'bold')
    
    
    % Plot ODD/EVEN positions
    
    Colors = {'b', 'r'};
    
    ODD.nanmean = nanmean(data2.nanmean([1,3],:));
    ODD.SE = (std(squeeze(nanmean(TwoBinary.ERP(:,[1,3],:),2)), 'omitnan'))/(sqrt(NSess)+2);
    
    EVEN.nanmean = nanmean(data2.nanmean([1,3]+1,:));
    EVEN.SE = (std(squeeze(nanmean(TwoBinary.ERP(:,[1,3]+1,:),2)), 'omitnan'))/(sqrt(NSess)+2);
    
    figure; fullScreenFig;
    shadedErrorBar(TwoBinary.Time, ODD.nanmean, ODD.SE, Colors{1});
    shadedErrorBar(TwoBinary.Time, EVEN.nanmean, EVEN.SE, Colors{2});
    
    % Legend
    idx = 2*4; idx = 2:4:idx;
    h = gca; h = h.Children(idx(1)); % first event
    h2 = gca; h2 = h2.Children(idx(2)); % second event
    
    leg = legend([h, h2], {'Odd', 'Even'});
    leg.AutoUpdate = 'off';
    leg.Box = 'off';
    
    title('Average Binary')
    
    AddLines_AC
    AdjAxes_AC
    
    xlabel('\fontsize{14} Time (s)', 'fontweight', 'bold')
    ylabel('\fontsize{14} Amplitude uV', 'fontweight', 'bold')
    
    
    % Run stats
    
    TimeTest = [.08 .2];
    TimeIndTest = find(TwoBinary.Time >= TimeTest(1) & TwoBinary.Time <= TimeTest(2));
    TimeTest = TwoBinary.Time(TimeIndTest);
    
    [H,p,CI,Stats] = ttest(data2.nanmean([1,3],TimeIndTest), data2.nanmean([1,3]+1,TimeIndTest));
    
    % Plot stats
    Stars = nan([1,length(p)]);
    alpha = .05;
    if find(p < alpha)
        val = get(gca, 'ylim'); val = 0.8*val(2);
        Stars(find(p < alpha)) = val;
        h3 = plot(TimeTest, Stars, '*k');
        legend([h,h2,h3],{'Even', 'Odd','pAdj <.05'});
    end
        
    
    % Plot extracted amplitudes from 8-11th positions
    
    figure; fullScreenFig; hold on % for P50, N100, P200 extracted amps
    set(gcf, 'name', 'Average Binary')
    Colors = {'b', 'c', 'g', 'm'}; % Colors = {'b', 'r'};
    
    clear Data
    Data{1} = TwoBinary.P50; Data{2} = TwoBinary.N100; Data{3} = TwoBinary.P200;
    
    for pos = 1:3
        
        subplot(1,3,pos)
        try, distributionPlot(Data{pos}, 'color', Colors); end
        legend(Positions); legend boxoff
        title(ERPS{pos})
        AdjAxes_AC
        %         set(gca, 'ylim', [-20 20])
        
    end
    
    % Plot extracted amplitudes for Even - Odd positions
    
    figure; fullScreenFig; hold on % for P50, N100, P200 extracted amps
    set(gcf, 'name', 'Average Binary')
    Colors = {'b', 'r'};
    
    clear Data p Stats
    
    for pos = 1:3
        
        Time2Use = sprintf('TimeInd%d', pos);
        
        Data{pos}(:,1) = vertcat(TwoBinary.(ERPS{pos})(:,1), TwoBinary.(ERPS{pos})(:,3));
        Data{pos}(:,2) = vertcat(TwoBinary.(ERPS{pos})(:,2), TwoBinary.(ERPS{pos})(:,4));
        
        subplot(1,3,pos)
        distributionPlot(Data{pos}, 'color', Colors);
        legend('Odd', 'Even'); legend boxoff
        title(ERPS{pos})
        AdjAxes_AC
        
        % Stats
        
        [H, p{pos} CI, Stats{pos}] = ttest(Data{pos}(:,1), Data{pos}(:,2));
        
        % Plot stats
        Stars = nan([1,3]);
        alpha = .05;
        if p{pos} < alpha
            val = get(gca, 'ylim'); val = 0.8*val(2);
            Stars(2) = val;
            plot(1:3, Stars, '*k');
            %                  leg.String{3} = 'pAdj <.05';
            legend({'Even', 'Odd','pAdj <.05'});
        end
        
        fprintf('\n%d Sess had a %s effect\n', sum(p{pos} < alpha), ERPS{pos});
    end
    
    save(saveName,'DATA', 'ALLData', 'BinaryData', 'InvBinaryData', 'TwoBinary');

    % Save all figures
    
     saveFigures_AC(outdir2)
end


