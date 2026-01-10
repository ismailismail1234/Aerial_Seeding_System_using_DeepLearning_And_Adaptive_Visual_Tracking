function img_out = overlayTrajectory(background, x_end, z_end)
% Overlay final seed position on background image

axisMin = -5;
axisMax = 5;

[H, W, ~] = size(background);

fig = figure('Visible','off','Units','pixels','Position',[100 100 W H]);
imshow(background,'XData',[axisMin axisMax],'YData',[axisMin axisMax])
set(gca,'YDir','normal')
hold on

plot(x_end, z_end,'ro','MarkerFaceColor','r','MarkerSize',5)

frame = getframe(gca);
img_out = frame2im(frame);
close(fig)
end
