// An on/off switch. The thumb slides, unless Windows is set to show no animations.
using System;
using System.Windows;
using System.Windows.Controls.Primitives;
using System.Windows.Media;
using System.Windows.Media.Animation;

namespace ClaudePresence;

public sealed class Switch : ToggleButton
{
    private const double Travel = 20;
    private readonly TranslateTransform slide = new();

    public override void OnApplyTemplate()
    {
        base.OnApplyTemplate();
        if (GetTemplateChild("PART_Thumb") is UIElement thumb) thumb.RenderTransform = slide;
        Move(false);
    }

    protected override void OnChecked(RoutedEventArgs e) { base.OnChecked(e); Move(true); }
    protected override void OnUnchecked(RoutedEventArgs e) { base.OnUnchecked(e); Move(true); }

    private void Move(bool animate)
    {
        var goal = IsChecked == true ? Travel : 0;
        if (!animate || !IsVisible || !SystemParameters.ClientAreaAnimation)
        {
            slide.BeginAnimation(TranslateTransform.XProperty, null);
            slide.X = goal;
            return;
        }
        slide.BeginAnimation(TranslateTransform.XProperty, new DoubleAnimation(goal, TimeSpan.FromMilliseconds(160))
        {
            EasingFunction = new CubicEase { EasingMode = EasingMode.EaseInOut },
        });
    }
}
