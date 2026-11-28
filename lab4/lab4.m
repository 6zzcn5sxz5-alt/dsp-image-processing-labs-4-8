function lab4
% Compare three spatial filters on two independent noise models.
rng(42, 'twister');
out = fileparts(mfilename('fullpath'));
clean = im2double(im2gray(imread('peppers.png')));
inputs = {imnoise(clean,'gaussian',0,0.01), imnoise(clean,'salt & pepper',0.05)};
names = ["Gaussian", "Salt and pepper"];
methods = ["Noisy", "Mean", "Gaussian", "Median"];
avg = fspecial('average',3);
gauss = fspecial('gaussian',[3 3],0.7);

figure('Color','w','Position',[100 100 1200 350]);
tiledlayout(1,3,'TileSpacing','compact');
nexttile; imshow(clean); title('Original');
for k = 1:2
    nexttile; imshow(inputs{k}); title(names(k));
end
set(findall(gcf,'Type','text'),'Color','k');
exportgraphics(gcf,fullfile(out,'noise.png'),'Resolution',125);

figure('Color','w','Position',[100 100 1200 570]);
tiledlayout(2,4,'TileSpacing','compact');
data = cell(8,4);
for k = 1:2
    noisy = inputs{k};
    results = {noisy, imfilter(noisy,avg,'replicate'), ...
        imfilter(noisy,gauss,'replicate'), medfilt2(noisy,[3 3],'symmetric')};
    for j = 1:numel(results)
        result = results{j};
        mse = mean((clean(:)-result(:)).^2);
        signalPower = mean(clean(:).^2);
        data((k-1)*4+j,:) = {names(k),methods(j),mse,10*log10(signalPower/mse)};
        nexttile; imshow(result); title(names(k) + " | " + methods(j));
    end
end
metrics = cell2table(data,'VariableNames',{'Noise','Method','MSE','SNR_dB'});
disp(metrics);
writetable(metrics,fullfile(out,'metrics.csv'));
set(findall(gcf,'Type','text'),'Color','k');
exportgraphics(gcf,fullfile(out,'filters.png'),'Resolution',125);
end
