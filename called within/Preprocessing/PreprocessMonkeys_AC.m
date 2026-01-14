
% This function runs preprocessing using a combination of
% custom-made functions and scripts and the Fieldtrip toolbox.

% In this preprocessing pipeline, we perform, in order:
% 1. Import data in *.mat format;
% 2. Preprocessing: band-pass frequency filtering;
% 3. Segmentation: 2s long epochs, time-locked to every tone onset;
% 4. Artifact suppression + Artifact rejection
% 5. Call ft_preprocessing again:
% A. Second round of frequency-filtering: parameters differ for ERP and TFR data;
% B. Linear detrending and remove high-order trends (polyremoval; both optional)
% NB: ERP data are re-segmented to -.5 to .5s relative to tone onsets
% before the new ft_preprocessing.

% Created in June 2020
% Written by Antonio Criscuolo


function PreprocessMonkeys_AC(subj, ERPTFR, STDpipeline)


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


% Here we go


for ff = 1:length(files)
    
    % Set up names first
    
    filename = sprintf('Sess%d M%d.mat', ff, subj);
    
    % Step 1: import and preprocess
    
    Name2save = ['but ' filename];
    saveName= fullfile(outdir, Name2save);
    
    % Step 3: segmentation
    
    Name2save2 = ['ep ' Name2save];
    saveName2= fullfile(outdir, Name2save2);
    
    % Step 3: artifact correction/suppression
    
    if STDpipeline == 1
        Name2save3 = ['AR ' Name2save2];
    else
        Name2save3 = ['AS ' Name2save2];
        Name2save3andAR = ['AR ' Name2save3];
    end
    
    saveName3= fullfile(outdir, Name2save3);
    saveName3andAR= fullfile(outdir, Name2save3andAR);
    
    % Step 4: new band-pass filtering and detrending
    
    Name2save4 = ['but2 nodtrend ' Name2save3andAR];
    saveName4= fullfile(outdir2, Name2save4);
    
    
    % Ready to go: let's check whether files already exist
    
    if ~exist(saveName4) % new fq-filter
        if ~exist(saveName3) % AS/AR
            if ~exist(saveName2) % epoching
                if ~exist(saveName) % preproc
                    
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
                    
                else
                    load(saveName)
                end
                
                % Segmentation
                
                fprintf('\nSegmentation on dataset N%d\n', ff)
                
                data = Segmentation_Monkeys_AC(data);
                
                save(saveName2, 'data');
                
            else
                load(saveName2);
                events = data.events;
            end
            
            if STDpipeline == 1
                
                fprintf('\nPerforming artifact rejection on dataset N%d\n', ff)
                
                [data, Artifacts] = ArtRejection_AC(data);
                
            else
                
                fprintf('\nPerforming artifact suppression on dataset N%d\n', ff)
                
                % Perform artifact suppression by means of temporal linear interpolation.
                % Computations are run ch-by-ch and trial-by-trial for accuracy.
                % Will make use of parallel computing toolbox to speed it up.
                
                [data, Artifacts] = ArtSuppression_AC(data, Normalize);
                
                save(saveName3, 'data');
                
                % Double-check: remove trials with unsuccessful AS
                [data, Nartifacts2] = ArtRejection_AC(data);
                events = data.events;
                
            end
            
            SaveName = ['Nart ' filename '.mat'];
            savingName= fullfile(outdir, SaveName);
            
            save(saveName3andAR, 'data');
            try % there may be no additional artifacts
                save(savingName, 'Artifacts', 'Nartifacts2');
            catch
                save(savingName, 'Artifacts');
            end
            
        else
            load(saveName3andAR);
            events = data.events;
        end
        
        % Shorten ERP data
        
        if ERPTFR == 1
            TOI = [-.5 .5];
            data = redefineTrial_AC(data, TOI);
        end
        
        % New fq filtering
        
        fprintf('\nNew round of Fq filtering on dataset N%d\n', ff)
        
        cfg= [];
        cfg.channel = 'EEG';
        cfg.continuous = 'no';
        cfg.dftfilter = 'no';
        if ERPTFR == 1
            cfg.bpfilter = 'yes'; % band-pass; other options: lp/hp/bs filters
            cfg.bpfreq = [1 30]; % according to what's up: bp/lp/hp freq
            cfg.bpfiltord = 4;
        else
            cfg.demean = 'yes'; % whole trial
            cfg.bpfilter = 'yes'; % low-pass; other options: lp/hp/bp filters
            cfg.bpfreq = [1 40]; % according to what's up: bp/lp/hp freq
            cfg.bpfiltord = 4;
        end
        cfg.detren = 'no';
        cfg.reref = 'no';
        cfg.polyremoval = 'no';
        
        data = ft_preprocessing(cfg, data);
        data.events = events;
        
        save(saveName4, 'data');
        
    end
end


