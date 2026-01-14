
% ComparativeAnalyses_Beat_AC

PosOI = 1:8;

for loops = 1:3
    
    if loops == 1
        data2load1 = 'G:\Monkeys\M1\DATAproc\TFR\meancorr\Results\TFR Peaks_MainEvents.mat';
        data2load2 = 'G:\Monkeys\M1\DATAproc\TFR\meancorr\Results\muband RegrModels.mat';
        FqOI = 'muband';
    elseif loops == 2
        data2load1 = 'G:\Monkeys\M3\DATAproc\TFR\meancorr\Results\TFR Peaks_MainEvents.mat';
        data2load2 = 'G:\Monkeys\M3\DATAproc\TFR\meancorr\Results\muband RegrModels.mat';
        FqOI = 'muband';
    else
        data2load1 = 'E:\DATA\Humans - Beatit\DATAproc\TFR\meancorr\Results\TFR Peaks_MainEvents.mat';
        data2load2 = 'E:\DATA\Humans - Beatit\DATAproc\TFR\meancorr\Results\lowbeta RegrModels.mat';
        FqOI = 'lowbeta';
    end
    
    
    % Load in data
    
    load(data2load1);
    load(data2load2)
    
    NPos = length(PosOI);
    
    %% Visualize models
    
    if loops < 3
        Names = fieldnames(BinaryBeat); Names = Names(1:2);
        NSess = 1:length(Names);
    else
        Names = fieldnames(BinaryBeat); 
        NSess = [3,4,5,17]; % selected subjects
    end
    
    Labels = {'BinaryBeat'};
    
    for ss = NSess
        
        % Display text
        fprintf('\n%s showed a binary beat pattern \non %d sequences\n', Names{ss}, BinaryBeat.(Names{ss}).N)
        fprintf('\na triplet beat pattern \non %d sequences\n', TripleBeat.(Names{ss}).N)
        fprintf('\nand a combined binary + triplet beat pattern \non %d sequences\n', CombBeat.(Names{ss}).N)
        fprintf('\n%d sequences were not classified\n', OtherBeat.(Names{ss}).N)
        
        Info2Display(ss,1) = BinaryBeat.(Names{ss}).N;
        Info2Display(ss,2) = TripleBeat.(Names{ss}).N;
        Info2Display(ss,3) = CombBeat.(Names{ss}).N;
        Info2Display(ss,4) = OtherBeat.(Names{ss}).N;
        
        % Data to retrieve
        if loops < 3
            data = squeeze(Peak.ERS.(FqOI).STD(ss,PosOI,:));
        else
            data = squeeze(Peak.ERS.(FqOI).STD(ss*2-1:ss*2,PosOI,:));
        end
        
        % Loop over beat structures
        
        for l = 1:length(Labels)
            
            BeatStr = eval((Labels{l}));
            
            % Create trial avg for plotting
            avgdata = [];
            for nn = 1:BeatStr.(Names{ss}).N
                indi = BeatStr.(Names{ss}).seqN(nn)*NPos-NPos+1 : BeatStr.(Names{ss}).seqN(nn)*NPos;
                avgdata = [avgdata; data(indi)];
            end
            
            % Prepare GA across sessions per beat-model type
            if ss == 1
                GA.(Labels{l}) = avgdata;
            else
                GA.(Labels{l}) = [GA.(Labels{l}); avgdata];
            end
        end
    end
    
    %% Extract amplitude ratio across positions
    
    plotBinary_Monkeys_AC(GA.BinaryBeat,PosOI)
    
end



