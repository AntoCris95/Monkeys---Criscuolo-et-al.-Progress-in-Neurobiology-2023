

% Load-in human data

path = "E:\DATA\Humans - Beatit\DATAproc\TFR\meancorr\Results\lowbeta RegrModels.mat";

% Beat modelling info
load(path)
clear TripleBeat OtherBeat CombBeat

% Load TFR data mat

fprintf('\nPreparing Human data\n')

load('E:\DATA\Humans - Beatit\DATAproc\TFR\meancorr\Results\FullData_MAT.mat')
Ntones = 8;
Sesss = 1:20;

% Prepare GA for STD

ALLdata.Humans.STD = [];
ALLdata.Humans.STDs = [];
ALLdata.Humans.STDw = [];

for sess = 1:length(Sesss)
    
    fprintf('\nFetching data for Subj%d\n', Sesss(sess))
    
    Subj = sprintf('Subj%d', Sesss(sess));
    seqN{sess} = BinaryBeat.(Subj).seqN; % retrieve sequence number
    Bs{sess} = BinaryBeat.(Subj).Bcoeff;  % get beta coefficients
    
    SubInd = Sesss(sess)*2-1:Sesss(sess)*2; % consider 2 sessions per subj
    tempdata = cat(2, squeeze(STD.lowbeta.nanmean(SubInd(1),1:Ntones,:,:)),  squeeze(STD.lowbeta.nanmean(SubInd(2),1:Ntones,:,:)));
    
    % STD
    ALLdata.Humans.STD{sess} = squeeze(nanmean(tempdata(:,seqN{sess},:)));
    
    % STDs
    data1 = squeeze(nanmean(tempdata(1:2:Ntones,seqN{sess}(Bs{sess} > 0),:))); % Pure Binary
    data2 = squeeze(nanmean(tempdata(2:2:Ntones,seqN{sess}(Bs{sess} < 0),:)));
    
    ALLdata.Humans.STDs{sess} = cat(1,data1,data2);
    clear data1 data2
    
    % STDw
    data1 = squeeze(nanmean(tempdata(1:2:Ntones,seqN{sess}(Bs{sess} < 0),:))); % Pure Binary
    data2 = squeeze(nanmean(tempdata(2:2:Ntones,seqN{sess}(Bs{sess} > 0),:)));
    
    ALLdata.Humans.STDw{sess} = cat(1,data1,data2);
    clear data1 data2
end


%% Load-in Monkey data 

MNames = {'M1', 'M3'};

for ss = 1:2
    
    fprintf('\nFetching data for %s\n', MNames{ss})
    
    path1 = 'G:\Monkeys\';
    Mnum = MNames{ss};
    path = fullfile(path1,Mnum,'DATAproc\TFR\meancorr\Results\muband RegrModels.mat');
    
    % Beat modelling info
    
    load(path)
    clear TripleBeat OtherBeat CombBeat
    
    % Load ERP data mat
    
    path = fullfile(path1,Mnum,'DATAproc\TFR\meancorr\Results\FullData_MAT.mat');
    load(path)
    Sesss = fieldnames(BinaryBeat);
    
    % Prepare GA for STD and S-w
    
    ALLdata.(Mnum).STD = [];
    ALLdata.(Mnum).STDs = [];
    ALLdata.(Mnum).STDw = [];
    
    for sess = 1:length(Sesss)
        
        Sess = Sesss{sess};
        seqN{sess} = BinaryBeat.(Sess).seqN; % retrieve sequence number
        Bs{sess} = BinaryBeat.(Sess).Bcoeff;  % get beta coefficients

        ALLdata.(Mnum).STD{sess} = squeeze(nanmean(STD.muband.nanmean(sess,:,seqN{sess},:),2));
    
        % Prepare STD S-w according to B coeff
        
        % STDs
        data1 = squeeze(nanmean(STD.muband.nanmean(sess,1:2:end,seqN{sess}(Bs{sess} > 0),:),2)); % Pure Binary
        data2 = squeeze(nanmean(STD.muband.nanmean(sess,2:2:end,seqN{sess}(Bs{sess} < 0),:),2)); % Inverse Binary
        
        ALLdata.(Mnum).STDs{sess} = cat(1,data1,data2);
        clear data1 data2
        
        % STDw
        data1 = squeeze(nanmean(STD.muband.nanmean(sess,2:2:end,seqN{sess}(Bs{sess} > 0),:),2)); % Pure Binary
        data2 = squeeze(nanmean(STD.muband.nanmean(sess,1:2:end,seqN{sess}(Bs{sess} < 0),:),2)); % Inverse Binary
        
        ALLdata.(Mnum).STDw{sess} = cat(1,data1,data2);
        clear data1 data2
    end
    
    % Model Info
    ModelInfo.(Mnum) = Info2Display;
    
end


%% Ready to plot

fprintf('\nReady to plot\n')

Colors = {'b', 'c', 'g', 'm'};
Names = fieldnames(ALLdata);

% Go with TFRs

TOI = [-0.1 0.35];

for nn = 1:length(Names)
    
    figure('color', 'white'); fullScreenFig
    
    Time = linspace(TOI(1), TOI(2), size(ALLdata.(Names{nn}).STD{1},2));
    
    for ss = 1:length(ALLdata.(Names{nn}).STD)
        
        data = [];
        data.nanmean = nanmean(ALLdata.(Names{nn}).STDs{ss});
        data.SE = std(ALLdata.(Names{nn}).STDs{ss}, 'omitnan')/sqrt(size(ALLdata.(Names{nn}).STDs{ss},2));
        
        data2 = [];
        data2.nanmean = nanmean(ALLdata.(Names{nn}).STDw{ss});
        data2.SE = std(ALLdata.(Names{nn}).STDw{ss}, 'omitnan')/sqrt(size(ALLdata.(Names{nn}).STDw{ss},2));
        
        subplot(4,6,ss); hold on;
        shadedErrorBar(Time, data.nanmean, data.SE, '-b');
        shadedErrorBar(Time, data2.nanmean, data2.SE, '-r');
        
        AdjAxes_AC
        AddLines_AC
        
        if nn == 3
        title(sprintf('Subj%d', ss))
        else
            title(sprintf('%s Sess%d', Names{nn},ss))
        end
        
        if ss == length(ALLdata.(Names{nn}).STD)
        h = gca; h = h.Children(end);
        h2 = gca; h2 = h2.Children(end-4);
        
        legend([h,h2], {'STDs', 'STDw'}); legend boxoff
        end
    end
end

