
function ShadedPlots_ERP_CompleteData(subj, BSLcorr)

% Create plots with shaded error bars


% Created in September 2020
% Written by Antonio Criscuolo


% Set up

if nargin < 1
    subj = input('Subject number?');
    BSLcorr= input('Use BSL-corrected data? 0= No, 1= Yes');
end

if BSLcorr == 0, disp('Using non-bsl corrected data'),
else disp('Using bsl-corrected data'), end


% Set up folders

datadir = getSubjDir(subj);

if BSLcorr == 1
    outdir= fullfile(datadir.subj, 'ERP', 'BSLcorr');
else
    outdir= fullfile(datadir.subj, 'ERP', 'meancorr');
end
lwdata= load(fullfile(datadir.main, 'ERPheader.mat'));

dataName= fullfile(outdir, 'Results', 'Data_MAT.mat');


% Set up parameters

ChLabels= {'Fz', 'F3', 'F4', 'Cz', 'Pz', 'Ref', 'AvgCh', 'FCch'};
ch= [6]; % 6= FC ch - Select channels of interest

NSessions = datadir.NSessions;

% Load in data

disp('Loading in data')
try load(dataName); dummy
catch
    data2Fieldtrip(subj, 1, 1, BSLcorr, 0),
    load(dataName);
end
disp('Setting up Shaded Plots')

%% Here we go

% Define Time frame of interest

TOF= [-0.15 0.4];

Time= dummy.time;
[TimeInd]= find(Time >= TOF(1) & Time <= TOF(2));
Time= Time(TimeInd);

% Define data of interest

figure('Color', 'White'); hold on
set(gcf, 'Position', [-15 83 1370 493]);

for figures = 1:3
    
    if figures == 1
        Labels= {'STDs', 'STDw'};
    elseif figures == 2
        Labels= {'DEVs', 'DEVw'};
    else
        Labels= {'DEV', 'STD'};
    end
    
    subplot(1,3,figures); hold on
    
    for ee= 1:length(Labels)
        
        data= getfield(dummy, Labels{ee});
        data(:,6,:)= nanmean(data(:,1:4,:),2);
        
        if ee == 1, Colors= '-b';    else, Colors= '-r';    end
        
        data1= [];
        data1.time= Time;
        data1.nanmean= squeeze(nanmean(nanmean(data(:, ch, TimeInd),1),2)); data1.nanmean= data1.nanmean';
        data1.SE= std(squeeze(nanmean(data(:, ch, TimeInd),2)))/sqrt(4+NSessions); %(NSessions);
        
        %% Let's plot
        
        Minvals= [];
        Maxvals= [];
        
        % Single plots
        
        shadedErrorBar(data1.time, data1.nanmean, data1.SE, Colors);
        %     title('STD s-w')
        %     legend(Labels)
        
        if ee == 2
            
            % Adjust font
            plot1=gcf; plot1= plot1.CurrentAxes;
            plot1.FontSize = 14;
            plot1.FontWeight = 'bold';
            
            xlabel('\fontsize{12} Time (s)', 'fontweight', 'bold')
            ylabel('\fontsize{12} Amplitude V', 'fontweight', 'bold')
            
            % Adjust axes
            Minvals= min(plot1.YLim);
            Maxvals= max(plot1.YLim);
            
            ylimit = [min(Minvals) max(Maxvals)];
            %[min(Minvals)+0.01*min(Minvals) max(Maxvals)+0.01*max(Maxvals)];
            ylim(ylimit);
            
            % Legend
            h = gca; h = h.Children(5); % first event
            h2 = gca; h2 = h2.Children(1); % second event
            
            leg = legend([h, h2],Labels);
            leg.AutoUpdate = 'off';
            leg.Box = 'off';
            
            % Add lines
            hline = refline([0,0]);
            hline.Color = 'k';
            line([0,0], ylimit, 'color','black','LineStyle','--');
            line([0.3,0.3], ylimit, 'color','black','LineStyle','--');
            
        else
            Data1 = squeeze(nanmean(data(:, 1:4, TimeInd),2));
        end
    end
    
    % Statistical testing
    
    Indi = [.05 .3];
    Indi = find(Time >= Indi(1) & Time <= Indi(2));
    
    p_crit = .05; %alpha/nperm
    [H,P,CI,STATS] = ttest(Data1(:,Indi), squeeze(data(:,ch,TimeInd(Indi))));
        
    % Plot stats
    Stars = nan(size(Data1,2));
    Stars(Indi(find(P < p_crit))) = 0.8*ylimit(2);
    plot(data1.time, Stars, '*k');
    leg.String{3} = 'pAdj <.05';
    
    clear p observeddifference effectsize p2Adjust Data1 data
    
end



