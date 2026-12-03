%% Digital Filter Assignment - sensor and 50 Hz audio hum
% Run this entire file in MATLAB with Signal Processing Toolbox installed.
% The script produces the requested figures, CSV results, and a text log.
% Source audio: MATLAB's built-in Handel example (or a permitted WAV file).
% AI assistance: initial code organization and analysis draft; the student
% must run the code, inspect the plots, and write their own listening notes.

clear; clc; close all;

%% User settings
audioFile = '';              % Empty = MATLAB Handel example; otherwise WAV path
playAudio = true;            % Listen to both at identical fixed playback gain
exportFigures = true;       % Save figures as high-resolution PNG files
scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
outDir = fullfile(scriptDir, 'figures');
if ~exist(outDir, 'dir'), mkdir(outDir); end

diaryFile = fullfile(scriptDir, 'results_summary.txt');
diary(diaryFile);
diary on;
fprintf('\nDIGITAL FILTER ASSIGNMENT - REPRODUCIBLE RESULTS\n');
fprintf('MATLAB version: %s\n', version);
signalToolbox = ver('signal');
if isempty(signalToolbox)
    diary off;
    error('Signal Processing Toolbox is required.');
end
fprintf('Signal Processing Toolbox: %s\n\n', signalToolbox.Version);

%% Part A - reproduce the specified sensor data exactly
FsSensor = 1000;                    % Hz
t = (0:1/FsSensor:2-1/FsSensor)'; % seconds; 2000 samples
rng(7);                            % fixed random noise realization
clean = sin(2*pi*5*t) + 0.35*sin(2*pi*12*t);
noise = 0.35*sin(2*pi*50*t) + 0.20*sin(2*pi*137*t) ...
      + 0.25*randn(size(t));
x = clean + noise;

fc = 20;                           % nominal cutoff in Hz
bFIR = fir1(60, fc/(FsSensor/2), 'low');
[bIIR,aIIR] = butter(4, fc/(FsSensor/2), 'low');
yFIR = filtfilt(bFIR, 1, x);
yIIR = filtfilt(bIIR, aIIR, x);

rmse = @(z,ref) sqrt(mean((z-ref).^2));
rmseInput = rmse(x,clean);
rmseFIR = rmse(yFIR,clean);
rmseIIR = rmse(yIIR,clean);

sensorTable = table({'Noisy input'; 'FIR order 60'; 'Butterworth IIR order 4'}, ...
    [rmseInput; rmseFIR; rmseIIR], ...
    'VariableNames', {'Signal','RMSE'});
disp('Sensor RMSE vs. known clean reference:');
disp(sensorTable);
writetable(sensorTable, fullfile(scriptDir,'sensor_rmse.csv'));

fprintf('FIR coefficients: %d numerator, 1 denominator (61 taps).\n',numel(bFIR));
fprintf('IIR coefficients: %d numerator, %d denominator.\n', ...
    numel(bIIR),numel(aIIR));
fprintf('Part A: spectral amplitudes at exact integer frequencies (2-s record)\n');
fprintf('  Frequency     Noisy         FIR          IIR\n');
for f = [5,12,50,137]
    fprintf(' %7.0f Hz  %10.5f  %10.5f  %10.5f\n',f, ...
        binAmplitude(x,FsSensor,f),binAmplitude(yFIR,FsSensor,f), ...
        binAmplitude(yIIR,FsSensor,f));
end
edgeMask = t < 0.06;
centerMask = t >= 0.8 & t < 1.2;
fprintf('FIR |error| mean, first 60 ms: %.5f; middle 0.8-1.2 s: %.5f\n', ...
    mean(abs(yFIR(edgeMask)-clean(edgeMask))), ...
    mean(abs(yFIR(centerMask)-clean(centerMask))));
fprintf('IIR |error| mean, first 60 ms: %.5f; middle 0.8-1.2 s: %.5f\n\n', ...
    mean(abs(yIIR(edgeMask)-clean(edgeMask))), ...
    mean(abs(yIIR(centerMask)-clean(centerMask))));

% Figure 1: sensor time samples at one common scale
fig1 = figure('Color','w','Position',[70 70 1050 490]);
sel = t <= 0.2;
plot(t(sel),clean(sel),'k-','LineWidth',2); hold on;
plot(t(sel),x(sel),'Color',[0.65 0.65 0.65],'LineWidth',0.85);
plot(t(sel),yFIR(sel),'Color',[0.05 0.42 0.8],'LineWidth',1.7);
plot(t(sel),yIIR(sel),'Color',[0.85 0.3 0.12],'LineWidth',1.7);
grid on; xlabel('Time (s)'); ylabel('Sensor amplitude (a.u.)');
title('Part A - clean, noisy, FIR, and IIR sensor signals (0-0.2 s)');
legend('Clean reference','Noisy input','FIR, filtfilt','IIR, filtfilt', ...
    'Location','best');
if exportFigures, exportgraphics(fig1,fullfile(outDir,'01_sensor_time.png'),'Resolution',220); end

% Figure 2: these are *single-pass* responses; filtfilt squares the magnitude
[HF,fResponse] = freqz(bFIR,1,8192,FsSensor);
[HI,~] = freqz(bIIR,aIIR,8192,FsSensor);
fig2 = figure('Color','w','Position',[70 70 1050 490]);
plot(fResponse,20*log10(max(abs(HF),1e-8)), ...
    'Color',[0.05 0.42 0.8],'LineWidth',1.9); hold on;
plot(fResponse,20*log10(max(abs(HI),1e-8)), ...
    'Color',[0.85 0.3 0.12],'LineWidth',1.9);
xline(fc,'k--','20 Hz nominal cutoff','LabelVerticalAlignment','top');
xlim([0 170]); ylim([-110 5]); grid on;
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
title('Part A - single-pass filter responses (freqz)');
legend('61-tap FIR','4th-order Butterworth IIR','Location','northeast');
if exportFigures, exportgraphics(fig2,fullfile(outDir,'02_sensor_responses.png'),'Resolution',220); end

% Figure 3: single-sided amplitude spectra, full two-second record
[fSpectrum,ampX] = singleSidedSpectrum(x,FsSensor,false);
[~,ampFIR] = singleSidedSpectrum(yFIR,FsSensor,false);
[~,ampIIR] = singleSidedSpectrum(yIIR,FsSensor,false);
fig3 = figure('Color','w','Position',[70 70 1050 490]);
plot(fSpectrum,ampX,'Color',[0.65 0.65 0.65],'LineWidth',1.05); hold on;
plot(fSpectrum,ampFIR,'Color',[0.05 0.42 0.8],'LineWidth',1.7);
plot(fSpectrum,ampIIR,'Color',[0.85 0.3 0.12],'LineWidth',1.7);
xlim([0 175]); grid on;
for f = [5 12 50 137]
    xline(f,':',sprintf('%d Hz',f),'Color',[0.65 0.65 0.65]);
end
xlabel('Frequency (Hz)'); ylabel('Single-sided amplitude (a.u.)');
title('Part A - noisy input and filtered spectra');
legend('Noisy input','FIR output','IIR output','Location','northeast');
if exportFigures, exportgraphics(fig3,fullfile(outDir,'03_sensor_spectra.png'),'Resolution',220); end

% Figure 4: RMSE comparison (reproducible values are in sensor_rmse.csv)
fig4 = figure('Color','w','Position',[70 70 800 470]);
bar([rmseInput,rmseFIR,rmseIIR],0.57,'FaceColor',[0.19 0.46 0.68]);
set(gca,'XTick',1:3,'XTickLabel',{'Noisy','FIR','IIR'});
ylabel('RMSE vs. clean signal (a.u.)');
title('Part A - quantitative error comparison'); grid on;
ylim([0 1.2*max([rmseInput,rmseFIR,rmseIIR])]);
for k=1:3
    vals=[rmseInput,rmseFIR,rmseIIR];
    text(k,vals(k)+0.012,sprintf('%.4f',vals(k)), ...
        'HorizontalAlignment','center','FontWeight','bold');
end
if exportFigures, exportgraphics(fig4,fullfile(outDir,'04_sensor_rmse.png'),'Resolution',220); end

%% Part B - Handel recording with added controlled 50 Hz hum
if isempty(audioFile)
    audioData = load('handel'); % contains y and Fs
    xClean = double(audioData.y(:));
    FsAudio = double(audioData.Fs);
    audioName = 'MATLAB Handel excerpt';
else
    [xIn,FsAudio] = audioread(audioFile);
    if size(xIn,2)>1, xIn=mean(xIn,2); end
    xClean = double(xIn(:));
    audioName = audioFile;
end
assert(FsAudio>102,'Audio sample rate must exceed 102 Hz.');
assert(51/(FsAudio/2)<1,'Normalized 51 Hz stop-band edge must be below 1.');
tAudio = (0:numel(xClean)-1)'/FsAudio;
xHum = xClean + 0.15*sin(2*pi*50*tAudio);
[bN,aN] = butter(2,[49 51]/(FsAudio/2),'stop');
[bW,aW] = butter(2,[45 55]/(FsAudio/2),'stop');
yAudio = filtfilt(bN,aN,xHum);
yWide = filtfilt(bW,aW,xHum);

% Isolate only the injected hum: filter the reference as a control as well.
cleanNarrow = filtfilt(bN,aN,xClean);
cleanWide = filtfilt(bW,aW,xClean);
injectedIn = xHum-xClean;
injectedAfterNarrow = yAudio-cleanNarrow;
injectedAfterWide = yWide-cleanWide;
centralAudio = tAudio>=1 & tAudio<=tAudio(end)-1;
if nnz(centralAudio)<100, centralAudio=true(size(tAudio)); end
ampBefore = toneAmplitudeLS(injectedIn(centralAudio),tAudio(centralAudio),50);
ampNarrow = toneAmplitudeLS(injectedAfterNarrow(centralAudio),tAudio(centralAudio),50);
ampWide = toneAmplitudeLS(injectedAfterWide(centralAudio),tAudio(centralAudio),50);
attenNarrow = 20*log10(max(ampNarrow,eps)/max(ampBefore,eps));
attenWide = 20*log10(max(ampWide,eps)/max(ampBefore,eps));
fprintf('Part B - source: %s; Fs: %.0f Hz; duration: %.2f s\n', ...
    audioName,FsAudio,tAudio(end));
fprintf('Injected 50 Hz hum amplitude (least-squares fit, middle section): %.6f\n',ampBefore);
fprintf('50 Hz hum amplitude after 49-51 Hz notch: %.6f (%.2f dB)\n',ampNarrow,attenNarrow);
fprintf('50 Hz hum amplitude after 45-55 Hz notch: %.6f (%.2f dB)\n',ampWide,attenWide);
fprintf('RMS change to clean audio by narrow notch: %.6f\n', ...
    sqrt(mean((cleanNarrow-xClean).^2)));
fprintf('RMS change to clean audio by wide notch:   %.6f\n\n', ...
    sqrt(mean((cleanWide-xClean).^2)));

% Figure 5: compare three traces using one common amplitude scale
showAudio = tAudio>=1 & tAudio<=1.20;
if ~any(showAudio), showAudio = tAudio <= min(0.20,tAudio(end)); end
fig5 = figure('Color','w','Position',[70 70 1080 790]);
ax1=subplot(3,1,1);
plot(tAudio(showAudio),xClean(showAudio),'k-','LineWidth',1.0); hold on;
plot(tAudio(showAudio),xHum(showAudio),'Color',[0.72 0.2 0.20],'LineWidth',0.9);
title('Part B - clean versus added 50 Hz hum');
legend('Clean recording','Hum added','Location','northeast');
ylabel('Audio amplitude'); grid on;
ax2=subplot(3,1,2);
plot(tAudio(showAudio),xHum(showAudio),'Color',[0.72 0.2 0.20],'LineWidth',0.9); hold on;
plot(tAudio(showAudio),yAudio(showAudio),'Color',[0.05 0.42 0.8],'LineWidth',1.0);
title('Narrow 49-51 Hz stop band');
legend('Hum added','Filtered narrow','Location','northeast');
ylabel('Audio amplitude'); grid on;
ax3=subplot(3,1,3);
plot(tAudio(showAudio),yAudio(showAudio),'Color',[0.05 0.42 0.8],'LineWidth',1.0); hold on;
plot(tAudio(showAudio),yWide(showAudio),'Color',[0.4 0.42 0.1],'LineWidth',0.9);
title('Narrow 49-51 Hz versus wide 45-55 Hz stop band');
legend('Filtered narrow','Filtered wide','Location','northeast');
xlabel('Time (s)'); ylabel('Audio amplitude'); grid on;
linkaxes([ax1,ax2,ax3],'xy');
if exportFigures, exportgraphics(fig5,fullfile(outDir,'05_audio_waveforms.png'),'Resolution',220); end

% Figure 6: Hann-windowed, single-sided amplitude spectrum of entire audio
[fAudio,sClean] = singleSidedSpectrum(xClean,FsAudio,true);
[~,sHum] = singleSidedSpectrum(xHum,FsAudio,true);
[~,sNarrow] = singleSidedSpectrum(yAudio,FsAudio,true);
[~,sWide] = singleSidedSpectrum(yWide,FsAudio,true);
fig6=figure('Color','w','Position',[70 70 1050 500]);
plot(fAudio,20*log10(max(sClean,1e-7)),'k-','LineWidth',1.1); hold on;
plot(fAudio,20*log10(max(sHum,1e-7)), ...
    'Color',[0.72 0.2 0.20],'LineWidth',1.15);
plot(fAudio,20*log10(max(sNarrow,1e-7)), ...
    'Color',[0.05 0.42 0.8],'LineWidth',1.3);
plot(fAudio,20*log10(max(sWide,1e-7)), ...
    'Color',[0.4 0.42 0.1],'LineWidth',1.1);
xline(50,'k--','50 Hz'); xlim([0 150]); grid on;
xlabel('Frequency (Hz)'); ylabel('Amplitude (dB re. 1)');
title('Part B - Hann-windowed audio spectra');
legend('Clean','Hum added','Narrow stop band','Wide stop band', ...
    'Location','northeast');
if exportFigures, exportgraphics(fig6,fullfile(outDir,'06_audio_spectra.png'),'Resolution',220); end

% Figure 7: compare how much neighboring audio each notch can suppress
[HN,fNotch] = freqz(bN,aN,16384,FsAudio);
[HW,~] = freqz(bW,aW,16384,FsAudio);
fig7=figure('Color','w','Position',[70 70 1050 470]);
plot(fNotch,20*log10(max(abs(HN),1e-9)), ...
    'Color',[0.05 0.42 0.8],'LineWidth',1.9); hold on;
plot(fNotch,20*log10(max(abs(HW),1e-9)), ...
    'Color',[0.4 0.42 0.1],'LineWidth',1.9);
xline(50,'k--','50 Hz'); xlim([35 65]); ylim([-90 4]); grid on;
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB, single-pass)');
title('Part B - narrow and wide Butterworth band-stop responses');
legend('Narrow 49-51 Hz','Wide 45-55 Hz','Location','southeast');
if exportFigures, exportgraphics(fig7,fullfile(outDir,'07_audio_notch_responses.png'),'Resolution',220); end

% Play without soundsc: a single fixed multiplier makes gains comparable.
if playAudio
    sharedGain = 0.80/max([1,max(abs(xHum)),max(abs(yAudio))]);
    fprintf('Playback gain for both signals: %.6f\n',sharedGain);
    fprintf('Playing hum-added audio, then filtered audio at SAME gain...\n');
    try
        sound(sharedGain*xHum,FsAudio);
        pause(numel(xHum)/FsAudio+0.5);
        sound(sharedGain*yAudio,FsAudio);
        pause(numel(yAudio)/FsAudio+0.5);
    catch playbackError
        warning('Playback unavailable: %s',playbackError.message);
    end
end

fprintf('\nFigures saved to: %s\n',outDir);
fprintf('Complete. Please inspect results and enter personal listening notes.\n');
diary off;

%% Helper functions (MATLAB R2016b or newer supports local script functions)
function amp = binAmplitude(sig,Fs,targetHz)
    N=numel(sig);
    k=round(targetHz*N/Fs)+1;
    fftSig=fft(sig);
    amp=2*abs(fftSig(k))/N;
end

function [f,a] = singleSidedSpectrum(sig,Fs,useHann)
    sig=double(sig(:));
    N=numel(sig);
    if useHann
        w=0.5-0.5*cos(2*pi*(0:N-1)'/N); % periodic Hann window
    else
        w=ones(N,1);
    end
    Y=fft((sig-mean(sig)).*w);
    nHalf=floor(N/2)+1;
    a=abs(Y(1:nHalf))/sum(w);
    if mod(N,2)==0
        a(2:end-1)=2*a(2:end-1);
    else
        a(2:end)=2*a(2:end);
    end
    f=(0:nHalf-1)'*Fs/N;
end

function amp = toneAmplitudeLS(sig,time,f0)
    % Fit sin(2*pi*f0*t), cos(2*pi*f0*t), and a DC offset.
    time=time(:); sig=sig(:);
    A=[sin(2*pi*f0*time),cos(2*pi*f0*time),ones(size(time))];
    coefficients=A\sig;
    amp=hypot(coefficients(1),coefficients(2));
end
