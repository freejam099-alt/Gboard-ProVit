package com.akshaykadam.pixelboard.extension.keyboard;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertSame;

import org.junit.Test;

/**
 * Locks the Shapes maths to the measurements taken from the iOS-style reference
 * screenshot (720x1600 px): letter key face ~62 x 103 px, corner radius ~14 px,
 * constant on a 177 px wide key.
 */
public class GboardKeyShapeTest {

    @Test
    public void iosRadiusMatchesMeasuredReference() {
        assertEquals(14f, GboardKeyShape.radius(GboardKeyShape.Preset.IOS, false, 62f, 103f), 1.5f);
    }

    @Test
    public void iosRadiusIsConstantAcrossKeyWidths() {
        float letter = GboardKeyShape.radius(GboardKeyShape.Preset.IOS, false, 62f, 103f);
        float wide = GboardKeyShape.radius(GboardKeyShape.Preset.IOS, true, 177f, 103f);
        assertEquals(letter, wide, 0.01f);
    }

    @Test
    public void expressiveKeepsLegacyRatios() {
        assertEquals(0.43f * 62f,
                GboardKeyShape.radius(GboardKeyShape.Preset.EXPRESSIVE, false, 62f, 103f), 0.01f);
        assertEquals(0.50f * 62f,
                GboardKeyShape.radius(GboardKeyShape.Preset.EXPRESSIVE, true, 62f, 103f), 0.01f);
    }

    @Test
    public void radiusNeverExceedsCapsule() {
        assertEquals(10f, GboardKeyShape.radius(GboardKeyShape.Preset.ROUNDED, false, 20f, 103f), 0.01f);
        assertEquals(0f, GboardKeyShape.radius(GboardKeyShape.Preset.IOS, false, 0f, 103f), 0f);
    }

    @Test
    public void unknownIdsFallBackToDefaults() {
        assertSame(GboardKeyShape.Preset.EXPRESSIVE, GboardKeyShape.Preset.fromId("nope"));
        assertSame(GboardKeyShape.GlassLevel.OFF, GboardKeyShape.GlassLevel.fromId(null));
    }

    @Test
    public void scaleAlphaKeepsRgb() {
        int out = GboardKeyShape.scaleAlpha(0xFF123456, 0.5f);
        assertEquals(0x123456, out & 0xFFFFFF);
        assertEquals(128, out >>> 24);
    }
}
