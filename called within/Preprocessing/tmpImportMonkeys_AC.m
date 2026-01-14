
% Import monkey data

function tmpImportMonkeys_AC(subj, ERPTFR, STDpipeline)


if nargin < 2
    subj= input('Subject number?');
    ERPTFR= input('ERP (1) or TFR (2) analysis?');
    STDpipeline = input('Pipeline with artifact rejection (1) or suppression(2)?'); % 2= artifact suppression with cubic interpolation
end

datadir = getSubjDir(subj);
outdir= datadir.subj;
Normalize = 1; % 0 = no normalization, works with a threshold of 85uV; 1 = normalize, threshold between 3-5.

if ERPTFR == 1
    outdir2 = fullfile(outdir, 'ERP');
else
    outdir2 = fullfile(outdir, 'TFR');
end

if ~exist(outdir)
    mkdir(outdir)
end
if ~exist(outdir2)
    mkdir(outdir2)
end

files = dir(fullfile(outdir, 'SON*.mat'));


%% Here we go


for ff = 1:length(files)
    
    % Set up names first
    
    filename = sprintf('Sess%d M%d.mat', ff, subj);
    
    % Step 1: import and preprocess
    
    Name2save = ['but ' filename];
    saveName= fullfile(outdir, Name2save);
    
    load(fullfile(outdir, files(ff).name)); % this is a 3D mat
    events = data.events;
    
    % % Preprocessing % %
    
    cfg= [];
    cfg.channel = {'Fz', 'F3', 'F4', 'Cz', 'Pz'};
    cfg.demean = 'no';
    cfg.padding = 'no';
    cfg.continuous = 'yes';
    cfg.dftfilter = 'no';
    cfg.bpfilter = 'yes'; % band-pass; other options: lp/hp/bs filters
    cfg.bpfreq = [0.1 40]; % according to what's up: bp/lp/hp freq
    cfg.bpfiltord = 4;
    cfg.detren = 'no';
    cfg.reref = 'no';
    % cfg.rerefchannel = % specify cell array of chs;
    
    data = ft_preprocessing(cfg, data);
    
    data.events = events;
    save(saveName, 'data');
    
end


