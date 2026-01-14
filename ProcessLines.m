

%% Processing lines for monkey data
% Loop over 2 subj


for subj = 1:2
    
    AddTrig2Data(subj) % subj
    
    % ERP
    PreprocessMonkeys_AC(subj, 1, 2) % PreprocessMonkeys_AC(subj, ERPTFR, STDpipeline)
    ProcessMonkeys_AC(subj, 1, 0, 2) % ProcessMonkeys_AC(subj, ERPTFR, datatype, BSLcorr)
    Pack_ERPdata(subj, 0)
    ERP_Peak2Peak(subj, 0) % subj, BSLcorr
    
    % Plotting
    ShadedPlots_ERP_CompleteData(subj, 0)
    
    %%%%%%%%
    
    % TFR
    PreprocessMonkeys_AC(subj, 2, 2) % PreprocessMonkeys_AC(subj, ERPTFR, STDpipeline)
    ProcessMonkeys_AC(subj, 2, 0, 2) % ProcessMonkeys_AC(subj, ERPTFR, datatype, BSLcorr)
    
    % Plotting
    ShadedPlots_TFR_CompleteData(subj, 0, 0, 1) % ShadedPlots_TFR_CompleteData(subj, BSLcorr, datatype, Plotting)
    
    %%%%%%%%
    
    % FFT
    Data4FFT_AC(subj)
    EntrainME_AC(subj)
    
    %%%%%%%%
    
    % Beat Modelling
    modelBeat_Monkeys_AC(subj, 0) % subj, BSLcorr
    Plots_ERP_BinaryBeat(subj, 0)
    
    Plots_ERP_OtherBeat(subj, 0)
    
end

%% More Figures

moreFigures4slides % both monkeys, in loop
ComparativeAnalyses_TFR_AC
ComparativeAnalyses_TFR2_AC
ComparativeAnalyses_Beat_AC


