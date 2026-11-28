function lab1
% Sampling, quantization, and intensity transformations.
out = fileparts(mfilename('fullpath'));
rgb = imread('peppers.png');
gray = im2gray(rgb);
fprintf('%s image: %d x %d, min %d, max %d\n', class(gray), size(gray,1), ...
    size(gray,2), min(gray,[],'all'), max(gray,[],'all'));
saveImages(out,'input',{rgb,gray},["Original RGB","Grayscale"]);
q6 = uint8(4*floor(double(gray)/4));
q4 = uint8(16*floor(double(gray)/16));
saveImages(out,'quantization',{gray,q6,q4},["8 bit","6 bit","4 bit"]);
fprintf('Occupied levels: %d, %d, %d\n',numel(unique(gray)),numel(unique(q6)),numel(unique(q4)));
normImage = mat2gray(gray);
stretch = imadjust(gray,[0.2 0.8],[0 1]);
saveImages(out,'stretch',{gray,normImage,stretch},["Original","Min-max normalized","Contrast stretched"]);
figure('Color','w','Position',[80 80 980 340]);
tiledlayout(1,2,'TileSpacing','compact');
nexttile; histogram(double(gray(:)),0:256,'FaceColor',[0.19 0.35 0.58]); title('Original histogram');
nexttile; histogram(double(stretch(:)),0:256,'FaceColor',[0.19 0.35 0.58]); title('Stretched histogram');
set(findall(gcf,'Type','text'),'Color','k');
set(findall(gcf,'Type','axes'),'Color','w','XColor','k','YColor','k');
exportgraphics(gcf,fullfile(out,'histograms.png'),'Resolution',130,'BackgroundColor','w');
saveImages(out,'gamma',{gray, imadjust(gray,[],[],0.6),imadjust(gray,[],[],1.6)}, ...
    ["Original","Gamma 0.6","Gamma 1.6"]);
small = imresize(gray,0.1,'nearest');
back = imresize(small,size(gray),'nearest');
aa = imresize(imresize(gray,0.1,'bicubic','Antialiasing',true),size(gray),'nearest');
saveImages(out,'sampling',{gray,small,back,aa}, ...
    ["Original","10% nearest","Nearest upscaling","Antialiased before reduction"]);
fprintf('Small image: %d x %d\n',size(small,1),size(small,2));
end

function saveImages(out, name, images, titles)
figure('Color','w','Position',[80 80 340*numel(images) 400]);
tiledlayout(1,numel(images),'TileSpacing','compact','Padding','compact');
for k = 1:numel(images)
    nexttile; imshow(images{k}); title(titles(k),'Color','k');
end
exportgraphics(gcf,fullfile(out,name+".png"),'Resolution',130,'BackgroundColor','w');
end
