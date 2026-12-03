/**
 * Gboard_Pro - Gboard Enhancement Mod
 *
 * Maintained and customized by Arafath (@smartworldarafath)
 * Repository: https://github.com/smartworldarafath/Gboard_Pro
 * Licensed under the GNU General Public License v3.0 (GPLv3)
 */
package com.akshaykadam.pixelboard.extension.settings;

import android.content.Context;
import android.content.SharedPreferences;

import com.akshaykadam.pixelboard.extension.keyboard.GboardKeyShape;
import com.akshaykadam.pixelboard.extension.keyboard.GboardKeyboardLiquidGlassRuntime;

/**
 * Stores the "Shapes" (key corner curvature) preset and the dummy liquid glass
 * level. Values are cached because the keycap drawable reads them on every draw.
 *
 * <p>Both settings only affect keycaps drawn by
 * {@link GboardKeyboardLiquidGlassRuntime} (Liquid Glass UI style).</p>
 */
public final class GboardKeyShapeSettings {
    public static final String PREF_KEY_SHAPE = "key_shape_preset";
    public static final String PREF_KEY_GLASS = "key_glass_level";

    private static volatile GboardKeyShape.Preset cachedShape;
    private static volatile GboardKeyShape.GlassLevel cachedGlass;

    private GboardKeyShapeSettings() {
    }

    public static GboardKeyShape.Preset shape(Context context) {
        GboardKeyShape.Preset cached = cachedShape;
        if (cached != null) {
            return cached;
        }
        GboardKeyShape.Preset value = GboardKeyShape.Preset.EXPRESSIVE;
        try {
            SharedPreferences prefs = context == null ? null : GboardPatchesSettings.preferences(context);
            if (prefs != null) {
                value = GboardKeyShape.Preset.fromId(prefs.getString(PREF_KEY_SHAPE, null));
            }
        } catch (Throwable ignored) {
        }
        cachedShape = value;
        return value;
    }

    public static GboardKeyShape.GlassLevel glass(Context context) {
        GboardKeyShape.GlassLevel cached = cachedGlass;
        if (cached != null) {
            return cached;
        }
        GboardKeyShape.GlassLevel value = GboardKeyShape.GlassLevel.OFF;
        try {
            SharedPreferences prefs = context == null ? null : GboardPatchesSettings.preferences(context);
            if (prefs != null) {
                value = GboardKeyShape.GlassLevel.fromId(prefs.getString(PREF_KEY_GLASS, null));
            }
        } catch (Throwable ignored) {
        }
        cachedGlass = value;
        return value;
    }

    public static void invalidateCache() {
        cachedShape = null;
        cachedGlass = null;
    }

    public static boolean writeShape(Context context, GboardKeyShape.Preset preset) {
        return write(context, PREF_KEY_SHAPE, preset == null ? null : preset.id);
    }

    public static boolean writeGlass(Context context, GboardKeyShape.GlassLevel level) {
        return write(context, PREF_KEY_GLASS, level == null ? null : level.id);
    }

    private static boolean write(Context context, String key, String value) {
        if (context == null || value == null) {
            return false;
        }
        try {
            SharedPreferences prefs = GboardPatchesSettings.preferences(context);
            if (prefs == null) {
                return false;
            }
            boolean ok = prefs.edit().putString(key, value).commit();
            invalidateCache();
            // Re-style any live keyboard so the new shape shows without a restart.
            GboardKeyboardLiquidGlassRuntime.onUiStyleModeChanged();
            return ok;
        } catch (Throwable throwable) {
            return false;
        }
    }
}
