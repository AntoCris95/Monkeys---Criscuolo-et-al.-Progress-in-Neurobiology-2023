

function [normData] = normalizeData_AC(data, dim, TimeInd, Type)

% This function normalizes data by scaling them to their std.

% Call as follows:
% [normData] = normalizeData_AC(data, dim, TimeInd, Type)

% If TimeInd (time indices) is provided, data is normalized relative to
% the mean in TimeInd (e.g. baseline) and scaled to the std.
% If TimeInd (time indices) is not provided, calculation is performed
% across all data points.

% The function is written for either 2D (Ntrials x NTimePoints) and
% 3D (Ntrials x NCh x NTimePoints) data.

% There are a number of normalization options (see at the bottom).
% The 1 in use atm is the following:
% normData = (data - meanData) ./ std(data);
% The 2 in use atm is:
% normData = log10(data);


% Created in March 2021
% Written by Antonio Criscuolo

if length(size(data)) > 3
    error('This function works on 2D and 3D data')
end

if ~exist('Type', 'var')
    Type = 1;
end

if Type == 2
    normData = log10(data);
else
    
    if length(size(data)) == 3 % 3D data
        
        if exist('TimeInd', 'var')
            if ~isempty(TimeInd)
                
                % Select Time of interest
                dataSel = data(:,:,TimeInd);
                
                % Calculate mean
                meanData = nanmean(nanmean(dataSel,3),find(~ismember(1:3,[2,3])));
            end
            
        else
            
            % Calculate mean
            meanData = nanmean(nanmean(data,3),find(~ismember(1:3,[2,3])));
            
        end
        
    elseif length(size(data)) == 2 % 2D data, trials by time
        
        if exist('TimeInd', 'var')
            
            % Select Time of interest
            dataSel = data(:,TimeInd);
            
            % Calculate mean
            meanData = nanmean(dataSel);
            
        else
            
            % Calculate mean
            meanData = nanmean(data);
            
        end
    end
    
    % Normalize data
    normData = (data - meanData) ./ std(data, '',dim,'omitnan');
    
end

% Center to mean 0
if length(size(data)) == 3 % 3D data
    meanData = nanmean(nanmean(normData,3));
else
    meanData = nanmean(normData,2);
end
normData = normData - meanData;






% ----------------------------------------------------------------------- %
% Here a list of options for normalization

% normData1 = normalize(data, 'scale'); % scales by the std
% normData2 = normalize(data, 'zscore');
% normData3 = (data - meanData) ./ mean(std(data));
% figure; plot(1:501, squeeze(normData))

% medianAbsDev = mean(median(abs(dataSel - median(dataSel))));

% normData1 = ((data - minData) / (maxData - minData)) *100;
% normData2 = ((data - maxData) ./ (data + maxData)) *100;
% normData3 = ((data - maxData) / (meanData + maxData)) *100;
%
% normData4 = ((data - meanData) ./ (data + meanData ));
% normData5 = ((data1 - meanData) / (meanData + maxData)) *100;

% Check them out

% figure('Color', 'White');
% subplot(2,3,1); plot(Time(Tind), squeeze(data));
% box off
% title('Orig data')
%
% subplot(2,3,2); plot(Time(Tind), squeeze(normData1(:,1,:)))
% box off
% title('Norm 1')
%
% subplot(2,3,3); plot(Time(Tind), squeeze(normData2(:,1,:)))
% box off
% title('Norm 2')
%
% subplot(2,3,4); plot(Time(Tind), squeeze(normData3(:,1,:)))
% box off
% title('Norm 3')
%
% subplot(2,3,5); plot(Time(Tind), squeeze(normData4(:,1,:)))
% box off
% title('Norm 4')
%
% subplot(2,3,6); plot(Time(Tind), squeeze(normData5(:,1,:))) % this is the one!
% box off
% title('Norm 5')



