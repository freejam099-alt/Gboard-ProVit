/**
 * Gboard_Pro - Gboard Enhancement Mod
 *
 * Maintained and customized by Arafath (@smartworldarafath)
 * Repository: https://github.com/smartworldarafath/Gboard_Pro
 * Licensed under the GNU General Public License v3.0 (GPLv3)
 */
package com.akshaykadam.pixelboard.extension.keyboard;

/**
 * Pure-Java key shape ("Shapes") math. No Android dependencies, so it can be
 * unit-tested on the JVM.
 *
 * <h3>Reference measurements (iOS-style keyboard screenshot, 720x1600 px)</h3>
 * <pre>
 *   key face (letter)  : 62.5 w x 100-103 h px   (pitch 69-70 px, row pitch ~115 px)
 *   corner radius      : 15.0 px (curve fit, rms 0.6 px) / 12.9 px (area-deficit, wide key)
 *                        -> mean ~14 px, CONSTANT for 62 px and 177 px wide keys
 *   r / key height     : 14 / 103 = 0.135
 *   r / min(w, h)      : 0.225 on a letter key but 0.125 on a wide key, so min-side is
 *                        NOT the right basis; the radius follows key HEIGHT.
 * </pre>
 * The keycap drawable already insets the key cell by 2.0 dp (x), 2.6 dp (top)
 * and 3.2 dp (bottom). At density 2.0 that gives a 61.5 x 103 px face, which
 * matches the reference face, so {@link Preset#IOS} only needs a height ratio.
 */
public final class GboardKeyShape {

    /** What a preset's ratio is multiplied with. */
    public enum Basis {
        /** Legacy behaviour: ratio * min(width, height). */
        MIN_SIDE,
        /** ratio * key face height (measured iOS behaviour). */
        HEIGHT
    }

    public enum Preset {
        /** Existing Gboard Pro look (near-capsule keys). Kept as default. */
        EXPRESSIVE("expressive", "Expressive (default)", Basis.MIN_SIDE, 0.43f, 0.50f),
        /** Measured from the iOS-style reference: r ~ 14 px on a 103 px tall face. */
        IOS("ios", "iOS", Basis.HEIGHT, 0.135f, 0.135f),
        /** Softer than iOS, still clearly a rounded rectangle. */
        ROUNDED("rounded", "Rounded", Basis.HEIGHT, 0.22f, 0.22f),
        /** Almost square keycaps. */
        SQUARE("square", "Squared", Basis.HEIGHT, 0.045f, 0.045f);

        public final String id;
        public final String title;
        public final Basis basis;
        public final float letterRatio;
        public final float functionalRatio;

        Preset(String id, String title, Basis basis, float letterRatio, float functionalRatio) {
            this.id = id;
            this.title = title;
            this.basis = basis;
            this.letterRatio = letterRatio;
            this.functionalRatio = functionalRatio;
        }

        public static Preset fromId(String id) {
            if (id != null) {
                for (Preset p : values()) {
                    if (p.id.equals(id)) {
                        return p;
                    }
                }
            }
            return EXPRESSIVE;
        }
    }

    /**
     * "Dummy" liquid glass levels. Nothing is really blurred or refracted; the
     * effect is faked with a translucent body, a specular streak and a bright
     * top edge, which is cheap enough to draw on every key every frame.
     */
    public enum GlassLevel {
        OFF("off", "Off", 0f, 1.00f),
        SUBTLE("subtle", "Subtle sheen", 0.55f, 1.00f),
        FROSTED("frosted", "Frosted glass", 1.00f, 0.84f);

        public final String id;
        public final String title;
        /** 0..1 multiplier for the specular streak and top-edge highlight. */
        public final float sheen;
        /** 0..1 alpha multiplier applied to the key body fill. */
        public final float bodyAlpha;

        GlassLevel(String id, String title, float sheen, float bodyAlpha) {
            this.id = id;
            this.title = title;
            this.sheen = sheen;
            this.bodyAlpha = bodyAlpha;
        }

        public static GlassLevel fromId(String id) {
            if (id != null) {
                for (GlassLevel g : values()) {
                    if (g.id.equals(id)) {
                        return g;
                    }
                }
            }
            return OFF;
        }
    }

    private GboardKeyShape() {
    }

    /**
     * Corner radius in the same unit as {@code width}/{@code height} (px).
     * Always clamped to {@code [0, min(w, h) / 2]} so it can never exceed a capsule.
     */
    public static float radius(Preset preset, boolean functionalOrSpace, float width, float height) {
        if (preset == null || width <= 0f || height <= 0f) {
            return 0f;
        }
        float ratio = functionalOrSpace ? preset.functionalRatio : preset.letterRatio;
        float base = preset.basis == Basis.HEIGHT ? height : Math.min(width, height);
        float r = base * ratio;
        float max = Math.min(width, height) / 2f;
        return Math.max(0f, Math.min(r, max));
    }

    /** Applies {@code alphaMul} (0..1) to the alpha channel of an ARGB color. */
    public static int scaleAlpha(int argb, float alphaMul) {
        float m = Math.max(0f, Math.min(1f, alphaMul));
        int a = Math.round(((argb >>> 24) & 0xFF) * m);
        return (a << 24) | (argb & 0x00FFFFFF);
    }
}
