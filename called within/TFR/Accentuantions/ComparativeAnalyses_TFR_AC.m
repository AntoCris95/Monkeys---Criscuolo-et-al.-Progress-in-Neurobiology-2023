

%% Comparative figure Humans - Monkeys


% Load-in Monkey data first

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
    
    for sess = 1:2
        Sess = Sesss{sess};
        seqN{sess} = BinaryBeat.(Sess).seqN; % retrieve sequence number
        Bs{sess} = BinaryBeat.(Sess).Bcoeff;  % get beta coefficients
    end
    
    % Prepare GA for STD
    
    ALLdata.(Mnum).STD = [];
    for sess = 1:2
        ALLdata.(Mnum).STD = [ALLdata.(Mnum).STD; squeeze(nanmean(STD.muband.nanmean(sess,:,seqN{sess},:),2))];
    end
    
    % Prepare STD S-w according to B coeff
    
    ALLdata.(Mnum).STDs = [];
    ALLdata.(Mnum).STDw = [];
    
    for sess = 1:2
        
        % STDs
        data1 = squeeze(nanmean(STD.muband.nanmean(sess,1:2:end,seqN{sess}(Bs{sess} > 0),:),2)); % Pure Binary
        data2 = squeeze(nanmean(STD.muband.nanmean(sess,2:2:end,seqN{sess}(Bs{sess} < 0),:),2)); % Inverse Binary
        
        ALLdata.(Mnum).STDs = cat(1,ALLdata.(Mnum).STDs, cat(1,data1,data2));
        clear data1 data2
        
        % STDw
        data1 = squeeze(nanmean(STD.muband.nanmean(sess,2:2:end,seqN{sess}(Bs{sess} > 0),:),2)); % Pure Binary
        data2 = squeeze(nanmean(STD.muband.nanmean(sess,1:2:end,seqN{sess}(Bs{sess} < 0),:),2)); % Inverse Binary
        
        ALLdata.(Mnum).STDw = cat(1,ALLdata.(Mnum).STDw, cat(1,data1,data2));
        clear data1 data2
    end
    
    % Model Info
    ModelInfo.(Mnum) = Info2Display(1:2,:,:,:);
    
end


% Load-in human data

path = "E:\DATA\Humans - Beatit\DATAproc\TFR\meancorr\Results\lowbeta RegrModels.mat";

% Beat modelling info
load(path)
clear TripleBeat OtherBeat CombBeat

% Load TFR data mat

fprintf('\nMoving to Human data\n')
 
load('E:\DATA\Humans - Beatit\DATAproc\TFR\meancorr\Results\FullData_MAT.mat')
Ntones = 8;
Sesss = [3,4,5,17];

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
    ALLdata.Humans.STD = [ALLdata.Humans.STD; squeeze(nanmean(tempdata(:,seqN{sess},:)))];
    
    % STDs
    data1 = squeeze(nanmean(tempdata(1:2:Ntones,seqN{sess}(Bs{sess} > 0),:))); % Pure Binary
    data2 = squeeze(nanmean(tempdata(2:2:Ntones,seqN{sess}(Bs{sess} < 0),:)));
    
    ALLdata.Humans.STDs = cat(1,ALLdata.Humans.STDs, cat(1,data1,data2));
    clear data1 data2
    
    % STDw
    data1 = squeeze(nanmean(tempdata(1:2:Ntones,seqN{sess}(Bs{sess} < 0),:))); % Pure Binary
    data2 = squeeze(nanmean(tempdata(2:2:Ntones,seqN{sess}(Bs{sess} > 0),:)));
    
    ALLdata.Humans.STDw = cat(1,ALLdata.Humans.STDw, cat(1,data1,data2));
    clear data1 data2
end

% Model Info

NSeq = 96*2;
Info2Display = (Info2Display / NSeq) *100;
ModelInfo.Humans = Info2Display(Sesss,:,:,:);

%% Ready to plot

fprintf('\nReady to plot\n')

figure('color', 'white'); fullScreenFig
Colors = {'b', 'c', 'g', 'm'};
Names = fieldnames(ModelInfo);

% Start from Model Info

for nn = 1:length(Names)
    
    subplot(2,3,nn)
    distributionPlot(ModelInfo.(Names{nn}), 'color', Colors)
    set(gca, 'fontsize', 14, 'fontweight', 'bold', 'xcolor', [1 1 1], 'ylim', [0 60])
    title(Names{nn})
    
end

% Go with TFRs

TOI = [-0.1 0.35];

for nn = 1:length(Names)
    
    Time = linspace(TOI(1), TOI(2), size(ALLdata.(Names{nn}).STD,2));
    
    data = [];
    data.nanmean = nanmean(ALLdata.(Names{nn}).STDs);
    data.SE = std(ALLdata.(Names{nn}).STDs, 'omitnan')/sqrt(size(ALLdata.(Names{nn}).STDs,1));

    data2 = [];
    data2.nanmean = nanmean(ALLdata.(Names{nn}).STDw);
    data2.SE = std(ALLdata.(Names{nn}).STDw, 'omitnan')/sqrt(size(ALLdata.(Names{nn}).STDw,1));

    subplot(2,3,nn+3); hold on;
    shadedErrorBar(Time, data.nanmean, data.SE, '-b');
    shadedErrorBar(Time, data2.nanmean, data2.SE, '-r');
    
    AdjAxes_AC
    AddLines_AC
    
    if nn < 3
        title('muband dynamics')
    else
        title('lowbeta dynamics')
    end
    
    h = gca; h = h.Children(end);
    h2 = gca; h2 = h2.Children(end-4);
    
    legend([h,h2], {'STDs', 'STDw'}); legend boxoff
    
end

    
