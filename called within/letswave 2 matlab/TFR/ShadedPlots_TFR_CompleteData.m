
function ShadedPlots_TFR_CompleteData(subj, BSLcorr, datatype, Plotting)

% Create plots with shaded error bars


% Created in May 2020
% Written by Antonio Criscuolo


% Set up

if nargin < 1
    subj = input('Subject number?');
    BSLcorr= input('Use BSL-corrected data? 0= No, 1= Yes');
    datatype= input('Use simple (0) or complex data (1)?');
    Plotting = input(sprintf('Single plots (1), Hold plots (2), \n Subplots All (0) or Main Subplots (3)?'));
end

if BSLcorr == 0, disp('Using non-bsl corrected data'),
else disp('Using bsl-corrected data'), end


% Set up folders

datadir = getSubjDir(subj);

if BSLcorr == 1
    outdir= fullfile(datadir.subj, 'TFR', 'BSLcorr');
else
    outdir= fullfile(datadir.subj, 'TFR', 'meancorr');
end
lwdata= load(fullfile(datadir.main, 'TFRheader.mat'));

dataName= fullfile(outdir, 'Results', 'Data_MAT.mat');

if datatype
    dataName= fullfile(outdir, 'Results', 'complex Data_MAT.mat');
end

% Set up parameters

ChLabels= {'Fz', 'F3', 'F4', 'Cz', 'Pz', 'Ref', 'AvgCh', 'FCch'};
ch= [6]; % 6= FC ch - Select channels of interest
Freqs= {'Delta', 'Theta', 'LowFreq', 'Alpha', 'LowBeta', 'Beta', 'HighBeta', 'MuBand', 'Gamma'};

NSessions = datadir.NSessions;

% Load in data

disp('Loading in data')
try load(dataName); dummy
catch
    data2Fieldtrip(subj, 2, 1, BSLcorr, datatype),
    load(dataName);
end
disp('Setting up Shaded Plots')

%% Here we go

% Define Time frame of interest

TOF= [-.3 .4];

Time= dummy.time;
[TimeInd]= find(Time >= TOF(1) & Time <= TOF(2));
Time= Time(TimeInd);

% Define data of interest

FigN = 1:length(Freqs)*3; % 3 Main Events, see below
FigN = reshape(FigN, [length(Freqs),3]);

for MainEv = 1%:3
    
    if MainEv == 1
        Labels= {'STDw', 'STDs'};
    elseif MainEv == 2
        Labels= {'DEVs', 'DEVw'};
    else
        Labels= {'DEV', 'STD'};
    end
    
    for ee= 1:length(Labels)
                
        data= getfield(dummy, Labels{ee});
        data(:,6,:,:)= nanmean(data(:,1:4,:,:),2);
        
        ch = 6;
        
        if ee == 1, Colors= '-b';    else, Colors= '-r';    end
        
        % Let's re-organize data according to frequencies:
        
        Fqs= size(data,3);
        Fqs= linspace(lwdata.header.ystart, lwdata.header.yend, Fqs);
        
        %Delta
        
        delta1= [];
        delta1.time= Time;
        Fq= find(Fqs >= 1 & Fqs <= 3);
        delta1.nanmean= squeeze(nanmean(nanmean(nanmean(data(:, ch, Fq, TimeInd),1),3),2)); delta1.nanmean= delta1.nanmean';
        delta1.SE= (std(squeeze(nanmean(nanmean(data(:, ch, Fq, TimeInd),3),2))))/sqrt(NSessions+length(Fq));
        
        %Theta
        
        theta1= [];
        theta1.time= Time;
        Fq= find(Fqs >= 4 & Fqs <= 8);
        theta1.nanmean= squeeze(nanmean(nanmean(nanmean(data(:, ch, Fq, TimeInd),1),3),2)); theta1.nanmean= theta1.nanmean';
        theta1.SE= (std(squeeze(nanmean(nanmean(data(:, ch, Fq, TimeInd),3),2))))/sqrt(NSessions+length(Fq));
        
        %Alpha
        
        alpha1= [];
        alpha1.time= Time;
        Fq= find(Fqs >= 8 & Fqs <= 12);
        alpha1.nanmean= squeeze(nanmean(nanmean(nanmean(data(:, ch, Fq, TimeInd),1),3),2)); alpha1.nanmean= alpha1.nanmean';
        alpha1.SE= (std(squeeze(nanmean(nanmean(data(:, ch, Fq, TimeInd),3),2))))/sqrt(NSessions+length(Fq));
        
        %Beta
        
        beta1= [];
        beta1.time= Time;
        Fq= find(Fqs >= 12 & Fqs <= 25);
        beta1.nanmean= squeeze(nanmean(nanmean(nanmean(data(:, ch, Fq, TimeInd),1),3),2)); beta1.nanmean= beta1.nanmean';
        beta1.SE= (std(squeeze(nanmean(nanmean(data(:, ch, Fq, TimeInd),3),2))))/sqrt(NSessions+length(Fq));
        
        %Low-Beta
        
        lowbeta1= [];
        lowbeta1.time= Time;
        Fq= find(Fqs >= 12 & Fqs <= 20);
        lowbeta1.nanmean= squeeze(nanmean(nanmean(nanmean(data(:, ch, Fq, TimeInd),1),3),2)); lowbeta1.nanmean= lowbeta1.nanmean';
        lowbeta1.SE= (std(squeeze(nanmean(nanmean(data(:, ch, Fq, TimeInd),3),2))))/sqrt(NSessions+length(Fq));
        
        %High-Beta
        
        highbeta1= [];
        highbeta1.time= Time;
        Fq= find(Fqs >= 20 & Fqs <= 25);
        highbeta1.nanmean= squeeze(nanmean(nanmean(nanmean(data(:, ch, Fq, TimeInd),1),3),2)); highbeta1.nanmean= highbeta1.nanmean';
        highbeta1.SE= (std(squeeze(nanmean(nanmean(data(:, ch, Fq, TimeInd),3),2))))/sqrt(NSessions+length(Fq));
        
        %Gamma
        
        gamma1= [];
        gamma1.time= Time;
        Fq= find(Fqs >= 25 & Fqs <= 35);
        gamma1.nanmean= squeeze(nanmean(nanmean(nanmean(data(:, ch, Fq, TimeInd),1),3),2)); gamma1.nanmean= gamma1.nanmean';
        gamma1.SE= (std(squeeze(nanmean(nanmean(data(:, ch, Fq, TimeInd),3),2))))/sqrt(NSessions+length(Fq));
        
        %Lowfreq
        
        lowfreq1= [];
        lowfreq1.time= Time;
        Fq= find(Fqs >= 1 & Fqs <= 8);
        lowfreq1.nanmean= squeeze(nanmean(nanmean(nanmean(data(:, ch, Fq, TimeInd),1),3),2)); lowfreq1.nanmean= lowfreq1.nanmean';
        lowfreq1.SE= (std(squeeze(nanmean(nanmean(data(:, ch, Fq, TimeInd),3),2))))/sqrt(NSessions+length(Fq));
        
        %Mu band
        
        muband1= [];
        muband1.time= Time;
        Fq= find(Fqs >= 8 & Fqs <= 15);
        muband1.nanmean= squeeze(nanmean(nanmean(nanmean(data(:, ch, Fq, TimeInd),1),3),2)); muband1.nanmean= muband1.nanmean';
        muband1.SE= (std(squeeze(nanmean(nanmean(data(:, ch, Fq, TimeInd),3),2))))/sqrt(NSessions+length(Fq));
        
        %% Let's plot
        
        AllFreqs = {'delta1', 'theta1', 'lowfreq1', 'alpha1', 'lowbeta1', 'beta1', 'highbeta1', 'muband1' 'gamma1'};
        
        if Plotting == 1
            
            for ffs = 1:length(AllFreqs)
                
                Minvals= [];
                Maxvals= [];
                
                data2use = eval(AllFreqs{ffs});
                
                % Single plots
                
                figure(FigN(ffs,MainEv)); hold on; 
                fig1= gcf;
                fig1.Color= [1 1 1];
                shadedErrorBar(data2use.time, data2use.nanmean, data2use.SE, Colors);
                title(sprintf('%s FC cluster', Freqs{ffs}))
                %         legend(Labels)
                
                if ee == 2
                    
                    set(gcf, 'Position', [403 243 676 423])
                    % Adjust font
                    plot1=gcf; plot1= plot1.CurrentAxes;
                    plot1.FontSize = 14;
                    plot1.FontWeight = 'bold';
                    
                    xlabel('Time (s)')
                    
                    if datatype
                        ylabel('Amplitude change')
                    else
                        ylabel('% Amplitude change')
                    end
                    
                    % Add lines
                    Minvals= min(plot1.YLim);
                    Maxvals= max(plot1.YLim);
                    
                    ylimit = [min(Minvals)+0.1*min(Minvals) max(Maxvals)+0.1*max(Maxvals)];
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
                end
            end
            
        elseif Plotting == 2
            
            % Single plots with hold
            
            figure('Color', 'White');
            shadedErrorBar(delta1.time, delta1.nanmean, delta1.SE,'-b')
            
            hold on
            
            %         shadedErrorBar(theta1.time, theta1.nanmean, theta1.SE,'-r')
            
            %         shadedErrorBar(alpha1.time, alpha1.nanmean, alpha1.SE,'-y')
            
            shadedErrorBar(lowbeta1.time, lowbeta1.nanmean, lowbeta1.SE,'-m')
            
            %         shadedErrorBar(gamma1.time, gamma1.nanmean, gamma1.SE,'-g')
            
            %         shadedErrorBar(lowfreq1.time, lowfreq1.nanmean, lowfreq1.SE,'-c')
            
            %         legend({'Delta', 'Theta', 'Alpha', 'Beta', 'Gamma', 'Low freq'});
            
        elseif Plotting == 0
            
            for ffs = 1:length(AllFreqs)
                
                % Subplot All
                
                data2use = eval(AllFreqs{ffs});
                
                figure(MainEv);
                fig1= gcf;
                fig1.Color= [1 1 1];
                
                subplot(2,3,ffs); hold on
                shadedErrorBar(data2use.time, data2use.nanmean, data2use.SE, Colors);
                title(sprintf('%s FC cluster', Freqs{ffs}))
                legend(Labels)
                
            end
            
        else
            
            % Main Subplots
            
            figure(1);
            fig1= gcf;
            fig1.Color= [1 1 1];
            
            subplot(2,2,1); hold on
            shadedErrorBar(delta1.time, delta1.nanmean, delta1.SE, Colors);
            title('Delta (1-2Hz) FC ch')
            legend(Labels)
            
            subplot(2,2,3); hold on
            shadedErrorBar(beta1.time, lowbeta1.nanmean, beta1.SE, Colors);
            title('Low-Beta (12-20Hz) FC ch')
            legend(Labels)
            
            subplot(2,2,4); hold on
            shadedErrorBar(beta1.time, highbeta1.nanmean, beta1.SE, Colors);
            title('High-Beta (20-25Hz) FC ch')
            legend(Labels)
            
            subplot(2,2,2); hold on
            shadedErrorBar(gamma1.time, gamma1.nanmean, gamma1.SE, Colors);
            title('Gamma (30-40) FC ch')
            legend(Labels)
            
        end
    end
end



