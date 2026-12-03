function lab7
% Traditional and learned denoising of the same noisy grayscale frame.
rng(42,'twister');
out = fileparts(mfilename('fullpath'));
clean = im2double(imread('cameraman.tif'));
sigma = 0.04;
noisy = imnoise(clean,'gaussian',0,sigma^2);
traditional = wiener2(noisy,[5 5],sigma^2);
learned = min(max(double(denoiseImage(single(noisy),denoisingNetwork('DnCNN'))),0),1);
names = ["Original","Noisy","Wiener","DnCNN"];
images = {clean,noisy,traditional,learned};
figure('Color','w','Position',[100 100 1200 400]);
tiledlayout(1,4,'TileSpacing','compact');
for k = 1:4
    nexttile; imshow(images{k}); title(names(k));
end
exportgraphics(gcf,fullfile(out,'denoising.png'),'Resolution',125);
metrics = zeros(3,3);
for k = 1:3
    result = images{k+1};
    metrics(k,:) = [immse(result,clean),psnr(result,clean),ssim(result,clean)];
end
results = array2table(metrics,'VariableNames',{'MSE','PSNR_dB','SSIM'});
results = addvars(results,names(2:4)','NewVariableNames','Method','Before','MSE');
disp(results);
writetable(results,fullfile(out,'metrics.csv'));
end
