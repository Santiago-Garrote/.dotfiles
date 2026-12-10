import QtQuick
import QtQuick.Effects

// Phosphor glow: an unoffset accent-colored shadow behind the source item.
// Use as `layer.enabled: true; layer.effect: GlowEffect { theme: ... }`.
MultiEffect {
	required property QtObject theme

	shadowEnabled: theme.effects.glowOpacity > 0
	shadowColor: theme.colors.accent
	shadowBlur: theme.effects.glowBlur
	shadowOpacity: theme.effects.glowOpacity
	shadowHorizontalOffset: 0
	shadowVerticalOffset: 0
	blurMax: 16
}
