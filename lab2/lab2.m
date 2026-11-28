function lab2
% Convolution, separability, unsharp masking, and boundaries.
out = fileparts(mfilename('fullpath'));
img = im2double(im2gray(imread('peppers.png')));
box3 = ones(3)/9;
box7 = ones(7)/49;
g = fspecial('gaussian',[1 7],1.2);
kernel = g'*g;
impulse = zeros(9);
impulse(5,5) = 1;
response = conv2(impulse,box3,'same');
figure('Color','w','Position',[80 80 480 400]);
ax = axes('Color','w','XColor','k','YColor','k');
imagesc(ax,response); axis image; colorbar('Color','k');
title('Response to a centered unit impulse','Color','k');
exportgraphics(gcf,fullfile(out,'impulse.png'),'Resolution',130,'BackgroundColor','w');
smoothed = imfilter(img,kernel,'replicate');
separable = imfilter(imfilter(img,g,'replicate'),g','replicate');
saveImages(out,'lowpass',{img,imfilter(img,box3,'replicate'),imfilter(img,box7,'replicate'),smoothed}, ...
    ["Original","Box 3 x 3","Box 7 x 7","Gaussian 7 x 7"]);
detail = img-smoothed;
saveImages(out,'sharpen',{img,smoothed,mat2gray(detail),min(max(img+detail,0),1)}, ...
    ["Original","Gaussian blur","Signed detail (scaled)","Unsharp mask"]);
sx = fspecial('sobel')';
gx = imfilter(img,sx,'replicate','conv');
gy = imfilter(img,sx','replicate','conv');
lap = imfilter(img,fspecial('laplacian',0.2),'replicate');
saveImages(out,'derivatives',{mat2gray(gx),mat2gray(gy),mat2gray(hypot(gx,gy)),mat2gray(lap)}, ...
    ["Sobel x","Sobel y","Gradient magnitude","Laplacian"]);
c0 = conv2(img,box3,'same');
c1 = imfilter(img,box3,0,'conv','same');
asym = [1 0 -1];
diffCorrelation = norm(imfilter(img,asym,0,'corr')-imfilter(img,asym,0,'conv'),'fro');
fprintf('Separable error %.3g, conv2 error %.3g, asymmetric corr/conv difference %.3g\n', ...
    max(abs(smoothed-separable),[],'all'),max(abs(c0-c1),[],'all'),diffCorrelation);
crops = {img(1:64,1:64)};
for mode = ["replicate","symmetric","circular"]
    frame = imfilter(img,box7,mode);
    crops{end+1} = frame(1:64,1:64);
end
saveImages(out,'boundaries',crops,["Original corner","Replicate","Symmetric","Circular"]);
end

function saveImages(out, name, images, titles)
figure('Color','w','Position',[80 80 335*numel(images) 380]);
tiledlayout(1,numel(images),'TileSpacing','compact','Padding','compact');
for k = 1:numel(images)
    nexttile; imshow(images{k}); title(titles(k),'Color','k');
end
exportgraphics(gcf,fullfile(out,name+".png"),'Resolution',130,'BackgroundColor','w');
end
