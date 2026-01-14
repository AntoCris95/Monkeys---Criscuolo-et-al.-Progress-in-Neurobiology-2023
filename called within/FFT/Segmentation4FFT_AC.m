
% This function is called during the newPreprocess_AC pipeline
% and applies segmentation to data according to specified parameters.

% Use data, datadir, name2save, fileN and ERPTFR as input parameters.
% Trigger information are automatically retrieved from raw *.trg files,
% edited according to experimental hypothesis and used to determine
% conditions and trials.
% Sample info are then used in the following artifact correction procedure.

% Created in March 2021
% Written by Antonio Criscuolo


function data = Segmentation4FFT_AC(data, datadir, fileN)

% Time info

Samp = 1/data.fsample;
Tpoints = length(data.time{1});
Time = data.time{1};

% Reconstruct triggers for sequences

for ee = 1:length(data.events)
    Events{ee} = data.events(ee).code;
    Onsets{ee} = data.events(ee).latency;
end

% Re-organize trials / sequences

SeqOnsets = find(strcmp(Events, '11')); % Every trigger code signals the beginning of a sound sequence
Ntrials = length(SeqOnsets);

for ee = 1:Ntrials-1
    Trials{ee} = Events(SeqOnsets(ee):SeqOnsets(ee+1)-1);
    Latency{ee} = cell2mat(Onsets(SeqOnsets(ee):SeqOnsets(ee+1)-1));
    Onset{ee} = cell2mat(Onsets(SeqOnsets(ee)));
end
Trials{end+1} = Events(SeqOnsets(Ntrials):end);
Latency{end+1} = cell2mat(Onsets(SeqOnsets(Ntrials):end));
Onset{end+1} = cell2mat(Onsets(SeqOnsets(Ntrials)));


% Setup some more parameters

Ntones = length(Trials{1}); % 13 tones;
ISO = round(Latency{1}(2) - Latency{1}(1),1); %ms
StimRate = round(1/ISO, 2); %Hz
Start = 0; PostStim = Ntones*ISO-ISO; % fake 'beginning' and 'end' time for the sequences

% Define segments

for ee = 1:Ntrials
    
    Ind = round(Latency{ee}(1)*data.fsample):round(Latency{ee}(end)*data.fsample);
    
    SegData.trial{ee} = data.trial{1}(:,Ind);
    SegData.time{ee} = linspace(0,PostStim, length(SegData.trial{ee})); % fake time
    SegData.sampleinfo(ee,:) = [round(Latency{ee}(1)*data.fsample), round(Latency{ee}(end)*data.fsample)];
end


data.trial = SegData.trial;
data.time = SegData.time;
data.sampleinfo = SegData.sampleinfo;
data.Ntones = Ntones;
data.seqStart = Start;
data.seqEnd = PostStim;
data.stimRate_Hz = StimRate;
data.ISO = ISO;
data.events = Trials;



