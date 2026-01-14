
%% Use this function to retrieve info about subject directories

% Created in March 2020
% Written by Antonio Criscuolo

function dir = getSubjDir(subj)


% G Drive
dir.main = 'E:\DATA\Monkeys';

if ~exist(dir.main)
    
    % E drive
    dir.main = 'E:\DATA\Monkeys';
    
end

if nargin <1
    subj= input('Subject number?');
end

if  subj == 1
    dir.raw = fullfile(dir.main, 'M1');
    dir.subj= fullfile(dir.main, 'M1', 'DATAproc');
    dir.NSessions= 21;
elseif subj == 2
    dir.raw = fullfile(dir.main, 'M2');
    dir.subj= fullfile(dir.main, 'M2', 'DATAproc');
    dir.NSessions= 25;
end

dir.subjN = subj;
dir.convfolder = 'E:\DATA\Monkeys\conversion';
