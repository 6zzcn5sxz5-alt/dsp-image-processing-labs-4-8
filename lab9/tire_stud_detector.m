function tire_stud_detector
% Detect compact, locally bright studs using classical image processing.
out = fileparts(mfilename('fullpath'));
files = ["studded_tire.jpeg";"summer_tire.jpg"];
counts = zeros(size(files));
classes = strings(size(files));
for k = 1:numel(files)
    image = imread(fullfile(out,files(k)));
    image = imresize(image,800/max(size(image,[1 2])));
    gray = im2double(im2gray(image));
    rough = imclose(gray < 0.74,strel('disk',8));
    tire = imerode(imfill(bwareafilt(rough,1),'holes'),strel('disk',8));
    smooth = imgaussfilt(gray,0.65);
    localContrast = imtophat(smooth,strel('disk',6));
    candidates = bwareaopen(tire & smooth > 0.72 & localContrast > 0.17,4);
    components = bwconncomp(candidates,8);
    props = regionprops(components,'Area','Perimeter','Eccentricity');
    studs = false(size(candidates));
    for j = 1:numel(props)
        shape = props(j);
        circularity = 4*pi*shape.Area/max(shape.Perimeter^2,eps);
        if shape.Area>=4 && shape.Area<=85 && circularity>=0.55 && shape.Eccentricity<=0.85
            studs(components.PixelIdxList{j}) = true;
            counts(k) = counts(k)+1;
        end
    end
    if counts(k)>=20
        classes(k) = "STUDDED TIRE";
    else
        classes(k) = "NON-STUDDED TIRE";
    end
    figure('Color','w','Position',[80 80 1250 560]);
    tiledlayout(1,4,'TileSpacing','compact','Padding','compact');
    nexttile; imshow(image); title('Input','Color','k');
    nexttile; imshow(tire); title('Tire area','Color','k');
    nexttile; imshow(candidates); title('Bright candidates','Color','k');
    nexttile; imshow(image); hold on;
    visboundaries(studs,'Color',[0 0.85 0.35],'LineWidth',0.9);
    title(sprintf('%s (%d)',classes(k),counts(k)),'Color','k');
    exportgraphics(gcf,fullfile(out,erase(files(k),[".jpeg",".jpg"])+"_detections.png"), ...
        'Resolution',130,'BackgroundColor','w');
end
results = table(files,counts,classes,'VariableNames',{'Input','AcceptedBlobs','PredictedClass'});
disp(results);
writetable(results,fullfile(out,'results.csv'));
end
