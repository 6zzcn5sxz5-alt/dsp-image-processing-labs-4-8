function lab3
% Ideal and Gaussian frequency filters, plus a matched convolution check.
out = fileparts(mfilename('fullpath'));
img = im2double(im2gray(imread('peppers.png')));
[m,n] = size(img);
F = fftshift(fft2(img));
[u,v] = meshgrid(-floor(n/2):ceil(n/2)-1,-floor(m/2):ceil(m/2)-1);
radius = hypot(u,v);
ideal = double(radius<=40);
gauss = exp(-radius.^2/(2*20^2));
lpIdeal = reconstruct(ideal.*F);
lpGauss = reconstruct(gauss.*F);
hp = reconstruct((1-gauss).*F);
saveImages(out,'spectrum',{img,mat2gray(log1p(abs(F)))},["Original","Centered log FFT magnitude"]);
saveImages(out,'lowpass',{ideal,gauss,img,lpIdeal,lpGauss}, ...
    ["Ideal mask","Gaussian mask","Original","Ideal LP","Gaussian LP"]);
saveImages(out,'highpass',{img,mat2gray(hp)},["Original","Gaussian-complement HP"]);
g = fspecial('gaussian',[1 7],1.2);
h = g'*g;
spatial = imfilter(img,h,'circular','conv');
matched = real(ifft2(fft2(img).*psf2otf(h,[m n])));
err = max(abs(spatial-matched),[],'all');
fprintf('Matched circular-convolution max error = %.4g\n',err);
fprintf('Ideal output range: [%.4f, %.4f]; Gaussian output range: [%.4f, %.4f]\n', ...
    min(lpIdeal,[],'all'),max(lpIdeal,[],'all'),min(lpGauss,[],'all'),max(lpGauss,[],'all'));
saveImages(out,'convolution',{spatial,matched,mat2gray(abs(spatial-matched))}, ...
    ["Spatial Gaussian (circular)","Same kernel via FFT","Roundoff difference (scaled)"]);
end

function img = reconstruct(F)
img = real(ifft2(ifftshift(F)));
end

function saveImages(out, name, images, titles)
figure('Color','w','Position',[80 80 300*numel(images) 350]);
tiledlayout(1,numel(images),'TileSpacing','compact','Padding','compact');
for k = 1:numel(images)
    nexttile; imshow(images{k}); title(titles(k),'Color','k');
end
exportgraphics(gcf,fullfile(out,name+".png"),'Resolution',130,'BackgroundColor','w');
end
