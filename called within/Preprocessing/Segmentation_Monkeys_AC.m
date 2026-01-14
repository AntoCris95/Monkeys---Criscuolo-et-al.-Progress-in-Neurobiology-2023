
% This function is called during the newPreprocess_AC pipeline
% and applies segmentation to data according to specified parameters.

% Use data, datadir, name2save, fileN and ERPTFR as input parameters.
% Trigger information are automatically retrieved from raw *.trg files,
% edited according to experimental hypothesis and used to determine
% conditions and trials.
% Sample info are then used in the following artifact correction procedure.

% Created in March 2021
% Written by Antonio Criscuolo


function data = Segmentation_Monkeys_AC(data, ERPTFR)


% Setup parameters

Samp = round(1/data.fsample,4); % sampling

ISI = 0.6; % inter-stimulus interval: 600ms
Dur = 0.05; % tone duration: 50ms

Tpoints = round((ISI+Dur) / Samp); % a tone every N Tpoints

% Pre - Post stimulus

if nargin == 2
    if ERPTFR == 1
        PreStim = -0.5;
        PostStim = 0.5; % 0.8 for longer seq
    else
        PreStim = -2;
        PostStim = 2;
    end
else
    PreStim = -2;
    PostStim = 2;
end

TpointsPre = abs(PreStim) / Samp;
TpointsPost = PostStim / Samp;


% A. Read-in trigger info from data structure

for tr = 1:length(data.events)
    TrgCode{tr} = data.events(tr).code;
    TrgLatency(tr) = data.events(tr).latency;
    
    % B. Extract onsets
    Onsets(tr) = find((data.time{1} - TrgLatency(tr)) > 0,1);
%     Onsets(tr) = round(TrgLatency(tr) / Samp);
end


% C. Apply segmentation

NEvents = tr;

% Every trigger code signals the onset of a single tone.
% From that sample, add pre-stim and post-stim to segment data.

for tt = 1:NEvents % sequence order
    
    TimeStart = Onsets(tt) - TpointsPre;
    TimeEnd = Onsets(tt) + TpointsPost;
    
    SegData.sampleinfo(tt,:) = [TimeStart TimeEnd];
    SegData.trial{tt} = data.trial{1}(:,TimeStart : TimeEnd);
    SegData.time{tt} = linspace(PreStim, PostStim, length(SegData.trial{tt}));
    
end

% Send back data structure

data.trial = SegData.trial;
data.time = SegData.time;
data.sampleinfo = SegData.sampleinfo;
