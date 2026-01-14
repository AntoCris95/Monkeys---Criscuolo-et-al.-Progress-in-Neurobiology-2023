

function data2Fieldtrip(subj, ERPTFR, Saveit, BSLcorr, datatype)


% Created in May 2020
% Written by Antonio Criscuolo


% Set up

if nargin < 4
    subj = input('Subject number?');
    ERPTFR = input('ERP (1) or TFR (2)?');
    Saveit= input('Save output? 0= No, 1= Yes');
    BSLcorr= input('Use BSL-corrected data? 0= No, 1= Yes');
end

if BSLcorr == 0, disp('Using non-bsl corrected data'),
else disp('Using bsl-corrected data'), end

% Set up folders

datadir = getSubjDir(subj);

if ERPTFR == 1
    if BSLcorr == 1
        outdir= fullfile(datadir.subj, 'ERP', 'BSLcorr');
    else
        outdir= fullfile(datadir.subj, 'ERP', 'meancorr');
    end
    lwdata= load(fullfile(datadir.main, 'ERPheader.mat'));
else
    if BSLcorr == 1
        outdir= fullfile(datadir.subj, 'TFR', 'BSLcorr');
    else
        outdir= fullfile(datadir.subj, 'TFR', 'meancorr');
    end
    lwdata= load(fullfile(datadir.main, 'TFRheader.mat'));
    Freqs= {'Delta', 'Theta', 'Alpha', 'Beta', 'Mu', 'Gamma', 'Lowfreq'};
end

Fq= lwdata.header.datasize(5);

saveName= fullfile(outdir, 'Results', 'Data_MAT.mat');

% Set up parameters

ChLabels= {'Fz', 'F3', 'F4', 'Cz', 'Pz', 'Ref', 'AvgCh', 'FCch'};
ch= [1:5]; % Select channels of interest

NSessions = datadir.NSessions;

%% Here we go

% if ~exist(saveName)
        
        disp('Preparing data for Fieldtrip')
        
        % We load in data, create GA for Main Events per session and store all the
        % data in a dummy structure which will be used for stats later
        
        dummy= [];
        dummy.label= {'Fz', 'F3', 'F4', 'Cz', 'Pz'};
        
        if ERPTFR == 2
            
            dummy.freq= linspace(lwdata.header.ystart,Fq/2,Fq);
            dummy.dimord= 'rpt_chan_freq_time';
            
            if BSLcorr == 1
                
                % Import bl corrected data (before GA) from main ERP or TFR folder
                files= dir(fullfile(outdir, 'avg blcorr *.mat'));
            else
                
                % Import no-bsl corrected data
                files= dir(fullfile(outdir, 'avg meancorr *.mat')); 
            end
            
        else
            
            dummy.dimord = 'rpt_chan_time';
            
            if BSLcorr == 1
                
                % Import bl corrected data (before GA) from main ERP or TFR folder
                files= dir(fullfile(outdir, 'bl *.mat'));
            else
                
                % Import no-bsl corrected data
                files= dir(fullfile(outdir, 'avg *.mat'));
            end
            
        end
        
        Ndatasets= length(files);
        
        Events= {'101', '1013', '102', '1023', '11', '111', '1113', '112', '1123', '1133' ...
            '121', '1213', '1223', '1233', '1243', '131', '1323', '1333', '1343', '1353' ...
            '21', '31', '41', '51', '61', '71', '81', '82', '91', '913', '92'};
        
        EventTypes= length(Events);
        
        % Define position of eventName in the header.name string
        
        EventName= strsplit(files(1).name, '.');
        EventName = strsplit(EventName{1}, ' ');
        Pos= find(strcmp(EventName, '101'));
        SessName= length(EventName);
        
        % Get Order of EventCodes
        
        EventName= []; % Retrieve name string
        EventCode= {}; % Retrieve event code
        
        for l= 1:Ndatasets
            EventName= strsplit(files(l).name, '.');
            EventName = strsplit(EventName{1}, ' ');
            EventCode{l}= EventName{Pos};
            Session= EventName{SessName}; Session= strsplit(Session, 'Sess');
            SessionN(l)= str2num(Session{2});
        end
        
        % Reorganize lists per SessionN
        
        [SessOrdered, order]= sort(SessionN);
        files= files(order);
        EventCode= EventCode(order);
        
        % Define Main events
        
        MainEvents= {'STD', 'STDs', 'STDw', 'DEV', 'DEVs', 'DEVw'};
        
        STDs= {'31', '51', '71', '91', '111', '131'};
        STDw= {'41', '61', '81', '101', '121'};
        DEVs= {'92', '112'};
        DEVw= {'82', '102'};
       
        % Organize conditions
        
        Cond1= [cellstr(STDs) cellstr(STDw)];
        Cond2= cellstr(STDs);
        Cond3= cellstr(STDw);
        
        Cond4= [cellstr(DEVs) cellstr(DEVw)];
        Cond5= cellstr(DEVs);
        Cond6= cellstr(DEVw);
        
        
        % Find the conditions of interest in Event list
        % and so, in the Peak matrix
        
        for hh= 1:length(Cond1)
            [pos1]= find(strcmp(EventCode, Cond1{hh}));
            if hh == 1
                Pos1 = pos1;
            else
                Pos1= [Pos1 pos1];
            end
        end
        for hh= 1:length(Cond2)
            [pos2]= find(strcmp(EventCode, Cond2{hh}));
            if hh == 1
                Pos2 = pos2;
            else
                Pos2= [Pos2 pos2];
            end
        end
        for hh= 1:length(Cond3)
            [pos3]= find(strcmp(EventCode, Cond3{hh}));
            if hh == 1
                Pos3 = pos3;
            else
                Pos3= [Pos3 pos3];
            end
        end
        for hh= 1:length(Cond4)
            [pos4]= find(strcmp(EventCode, Cond4{hh}));
            if hh == 1
                Pos4 = pos4;
            else
                Pos4= [Pos4 pos4];
            end
        end
        for hh= 1:length(Cond5)
            [pos5]= find(strcmp(EventCode, Cond5{hh}));
            if hh == 1
                Pos5 = pos5;
            else
                Pos5= [Pos5 pos5];
            end
        end
        for hh= 1:length(Cond6)
            [pos6]= find(strcmp(EventCode, Cond6{hh}));
            if hh == 1
                Pos6 = pos6;
            else
                Pos6= [Pos6 pos6];
            end
        end
        
        
        %% Create a matrix for Main Events
        
        for uu= 1:length(MainEvents)
            
            File2load= sprintf('Pos%d', uu); %to eval
            POS= eval(File2load);
            
            Condi= 1:length(POS)/NSessions;
            
            for ss = 1:NSessions
                
                Data= [];
                condi= Condi*NSessions-(NSessions-1);
                condi= condi+ss-1;
                
                for cc= Condi
                    
                    data= load(fullfile(outdir, files(POS(condi(cc))).name));
                    Fq= size(data.data, 5);
                    
                    if ERPTFR == 2
                        Time= linspace(lwdata(1).header.xstart, abs(lwdata(1).header.xstart), size(data.data,6));
                    else
                        Time= linspace(lwdata(1).header.xstart, lwdata(1).header.xend, size(data.data,6));
                    end
                    
                    dummy.time = Time;
                    
                    if size(data.data,6) > length(dummy.time)
                        
                        timebins= Time(end) - Time(end-1);
                        value= round(size(data.data,6)*timebins);
                        Time2= linspace(-value/2,value/2,size(data.data,6));
                        timeInd= find(Time2 >= Time(1) & Time2 <= Time(end));
                        while length(timeInd) < length(dummy.time)
                            timeInd(end+1) = timeInd(end)+1;
                        end
                        Data(1,:,1,cc,1:Fq,:)= data.data(:,ch,:,:,:,timeInd);
                    else
                        Data(1,:,1,cc,1:Fq,:)= data.data(:,ch,:,:,:,:);
                    end
                    
                end
                
                
                if uu == 1
                    dummy.STD(ss,:,:,:)= squeeze(nanmean(Data,4));
                    DATA.STD(ss,:,:,:) = squeeze(Data);
                elseif uu == 2
                    dummy.STDs(ss,:,:,:)= squeeze(nanmean(Data,4));
                    DATA.STDs(ss,:,:,:) = squeeze(Data);
                elseif uu == 3
                    dummy.STDw(ss,:,:,:)= squeeze(nanmean(Data,4));
                    DATA.STDw(ss,:,:,:) = squeeze(Data);
                elseif uu == 4
                    dummy.DEV(ss,:,:,:)= squeeze(nanmean(Data,4));
                    DATA.DEV(ss,:,:,:) = squeeze(Data);
                elseif uu == 5
                    dummy.DEVs(ss,:,:,:)= squeeze(nanmean(Data,4));
                    DATA.DEVs(ss,:,:,:) = squeeze(Data);
                elseif uu == 6
                    dummy.DEVw(ss,:,:,:)= squeeze(nanmean(Data,4));
                    DATA.DEVw(ss,:,:,:) = squeeze(Data);
                end
                
            end
        end
        
        if Saveit
            
            % Save this structure
            disp('Saving data before moving to stats')
            save(saveName, 'dummy', 'DATA');
            
        end
        
% end


