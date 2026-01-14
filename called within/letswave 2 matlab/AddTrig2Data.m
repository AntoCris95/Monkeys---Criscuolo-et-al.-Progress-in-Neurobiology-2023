

%% This function transforms data into a format readable in letswave.

% 1. Data are imported in Matlab and organized in a mat structure.
% 2. A header structure with the same name is created:
%   this contains all the info about the data and makes it readable by letswave.
% 3. Events are renamed according to their position along the stimulus sequence (1-13)
%   and to whether they are STD (1) or DEV (2) tones.


% Antonio Criscuolo, January 2020


function AddTrig2Data(subj)

% Set up directories

dirname = getSubjDir(subj); % Retrieve subj info

data_dir = dirname.raw;
output_dir = dirname.subj;

convfolder= dirname.convfolder;

if ~exist(output_dir)
    mkdir(output_dir)
end


% Read in data

if ~exist('data_list','var')
    data_list = dir(fullfile(data_dir,'*.mat')); % .mat data list
    num_files = length(data_list); % N files
    blank = [1:1:num_files]; % preallocate
    data_list = {data_list(blank).name}; % create data list
end

dataset_dummy = load(fullfile(convfolder, 'dataset.mat'));
dataset_dummy = dataset_dummy.data; % data file (6D)

% Get lw lists and file name

Filenames = strrep(data_list,'.mat','');

% Preset channel labels

chan_labs = {'Fz','F3','F4','Cz','Pz','EOG'}; % the last ch is Ref, will change it later

% Load in previous letswave files to use as templates

header_dummy = load(fullfile(convfolder,'dataset_header.mat'));
header_dummy = header_dummy.header; % header information

dummy_labels = {header_dummy.chanlocs(1:length(header_dummy.chanlocs(:))).labels};

% Use header labels for our channels

chan_inds = ones(length(chan_labs),1)*NaN;
for i = 1:length(chan_labs)
    chan_inds(i) = find(strcmp(chan_labs{i},dummy_labels));
end

header_dummy.chanlocs = header_dummy.chanlocs(chan_inds);
header_dummy.events = header_dummy.events(1);

% Rename EOG -> online Ref
header_dummy.chanlocs(6).labels= 'Ref';


% ADD description of data info
% dim 1 = Epochs
% dim 2 = Channels
% dim 3 = ??
% dim 4 = ??
% dim 5 = Freq
% dim 6 = Time-points

%% Transform all data

for l = 1:num_files
    
    fprintf('\nLooping over file %d / %d\n', l, num_files)
    
    cur_filename = data_list{l}; % get filename
    
    saveName = fullfile(output_dir,cur_filename);
    
%     if ~exist(saveName)
        
        CUR_DATA = load(fullfile(data_dir,cur_filename)); % load data
        CUR_DATA = CUR_DATA.Recording; % select data from loaded struct
        
        triggers_all_temp = CUR_DATA.epocs; % trigger structures
        
        % Extract triggers and put them in order
        
        triggers_labels_all = [];
        triggers_times_all = [];
        
        fieldNames = fieldnames(triggers_all_temp);
        fieldNames = sort(fieldNames);
        
        % Set up DEV
        
        DEV1_onset_times = triggers_all_temp.(fieldNames{1}).onset; % Add onset info
        DEV1_labels = cell(length(DEV1_onset_times),1); % preallocate
        DEV1_labels(1:length(DEV1_onset_times)) = {'DEV'}; % Rename events as you wish
        triggers_labels_all = [triggers_labels_all;DEV1_labels]; % Put into trigger list
        triggers_times_all = [triggers_times_all;DEV1_onset_times]; % Put into trigger onset list
        
        % Set up STD
        
        STD1_onset_times = triggers_all_temp.(fieldNames{2}).onset;
        STD1_labels = cell(length(STD1_onset_times),1);
        STD1_labels(1:length(STD1_onset_times)) = {'STD'}; % Rename events as you wish
        triggers_labels_all = [triggers_labels_all;STD1_labels];
        triggers_times_all = [triggers_times_all;STD1_onset_times];
        
        
        [triggers_times_all,sort_ind] = sortrows(triggers_times_all); % Reorganize with ascending sorting
        triggers_labels_all = triggers_labels_all(sort_ind);
        
        num_triggers = length(triggers_times_all);
        
        %% Rename STD and DEV events with a code
        
        % For their position within the trial 1:13
        
        sequence = 1:13; sequence = sequence';
        sequence = repmat(sequence, [1, floor(num_triggers/max(sequence))]); % Rep mat for the num of triggers
        
        % Create Coding for positions and events
        
        Coding= cell(size(sequence));
        
        % and for STD (1) and DEV (2)
        
        [indSTD]= find(strcmp(triggers_labels_all, 'STD')); % localize events
        if length(indSTD) > 1240
            indSTD(1240:end) = [];
        end
        [indDEV]= find(strcmp(triggers_labels_all, 'DEV'));
        Code3 = zeros(length(indDEV),5); % preallocate
        if length(indDEV) > 1180
            indeDEV(1181:end) = [];
        end
        
        for i = 1:length(indSTD)
            Coding{indSTD(i)}= [num2str(sequence(indSTD(i))), '1']; % Code STD events with '1'
        end
        
        for i = 1:length(indDEV)
            Coding{indDEV(i)}= [num2str(sequence(indDEV(i))), '2']; % Code DEV events with '2'
            code3= indDEV(i)+1: indDEV(i)+length(sequence(indDEV(i)):13)-1;
            Code3(i,1:length(code3))= code3;
        end
        
        for i= 1:size(Code3,1)
            for ii= 1:size(Code3,2)
                if Code3(i,ii) ~= 0
                    Coding{Code3(i,ii)}= [num2str(sequence(Code3(i, ii))), num2str(ii), '3']; % Code STD events after DEV with '3'
                end
            end
        end
        
        
        CodingNew= [];
        
        for i= 1:size(Coding,2)
            CodingNew= vertcat(CodingNew, Coding(:,i));
        end
        
        Coding= CodingNew; clear CodingNew
        
        %% Organize data and header
        
        info_all = CUR_DATA.info; % information structures
        
        epochs_all = CUR_DATA.streams; % epoch structures
        audio_chans = epochs_all.Wave; % audio files used
        eeg_chans = epochs_all.EEGx; % eeg data
        
        % Get data
        
        data_temp = eeg_chans.data;
        
        % Create a Fieldtrip-like data structure
        
        data = [];
        data.trial = {data_temp};
        data.fsample = 610.3516;
        data.time = {linspace(0,(size(data_temp,2)-1)*(1/data.fsample), size(data_temp,2))};
        data.sampleinfo = [1 length(data.time)];
        data.label = chan_labs;
        
        % Create header information
        
        header          = header_dummy;
        header.datasize = size(data);
        header.xstep    = eeg_chans.fs;
        header.name     = Filenames{l};
        
        for k = 1:num_triggers
            
            header.events(k).code = Coding{k};
            header.events(k).latency = triggers_times_all(k);
            header.events(k).epoch = 1;
            
            data.events(k).code = Coding{k};
            data.events(k).latency = triggers_times_all(k);
            data.events(k).epoch = 1;
            
        end
        
        % And save
        
        save(saveName,'data');
        save(fullfile(output_dir,['header ' cur_filename]),'header');
        
        lw_name =  strrep(cur_filename,'.mat','.lw6');
        save(fullfile(output_dir,['header ' lw_name]),'header');
        
%     end
end


