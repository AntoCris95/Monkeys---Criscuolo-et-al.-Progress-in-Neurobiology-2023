
%% New Binary amp diff sequence plot

load('E:\DATA\Monkeys\M3\DATAproc\TFR\meancorr\Results\muband RegrModels.mat');

Ratio = diff(GA.BinaryBeat(:,1:end),[],2); 

% Distinguish binary and inverse binary per subj

SubjNames = fieldnames(BinaryBeat);

Ntrials = 100;
Pos = []; Neg = [];
PosN = []; NegN = [];

for ss = 1:length(SubjNames)
    
    tmp = BinaryBeat.(SubjNames{ss}).Bcoeff > 0;
    Pos = [Pos tmp]; PosN = [PosN; (sum(tmp) / Ntrials)*100];
    
    tmp = BinaryBeat.(SubjNames{ss}).Bcoeff < 0;
    Neg = [Neg tmp]; NegN = [NegN; (sum(tmp) / Ntrials)*100];
    
end

Pos = logical(Pos);
Neg = logical(Neg);

PureBinary = Ratio(Pos,:);
InvBinary = Ratio(Neg,:);

figure; fullScreenFig
plot(PureBinary', 'b', 'linewidth', 2); hold on
plot(InvBinary', 'c', 'linewidth', 2); hold on

% And some violin plots

figure; set(gcf, 'color', 'white', 'position', [412 236 269 299])
distributionPlot([PosN, NegN], 'color', {'b', 'c'})
set(gca, 'fontsize', 12, 'fontweight', 'bold')
legend({'S-w', 'w-S'}); legend boxoff

a = gca; a.YLim = a.YLim*1.5;
