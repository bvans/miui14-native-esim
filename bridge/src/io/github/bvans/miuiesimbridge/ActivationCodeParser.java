package io.github.bvans.miuiesimbridge;

import android.net.Uri;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.util.Locale;

/**
 * Parses and normalizes GSMA SGP.22 LPA activation codes from HTTPS universal
 * links (esimsetup.android.com / esimsetup.apple.com) or direct LPA URIs.
 */
final class ActivationCodeParser {
    private static final int MAX_CODE_LENGTH = 1024;

    private ActivationCodeParser() {
    }

    static String extractFromUri(Uri uri) {
        if (uri == null) {
            return null;
        }
        String scheme = uri.getScheme();
        if (scheme == null) {
            return null;
        }
        String lowerScheme = scheme.toLowerCase(Locale.ROOT);
        if ("lpa".equals(lowerScheme)) {
            return normalize(uri.toString());
        }
        if ("https".equals(lowerScheme) || "http".equals(lowerScheme)) {
            String cardData = uri.getQueryParameter("carddata");
            if (cardData == null || cardData.trim().isEmpty()) {
                cardData = uri.getQueryParameter("cardData");
            }
            if (cardData == null || cardData.trim().isEmpty()) {
                cardData = uri.getQueryParameter("activationCode");
            }
            return normalize(cardData);
        }
        return null;
    }

    static String normalize(String raw) {
        if (raw == null) {
            return null;
        }
        String value = raw.trim();
        if (value.isEmpty() || value.length() > MAX_CODE_LENGTH) {
            return null;
        }
        // Handle single double-encoding cases such as LPA%3A1%24...
        String upper = value.toUpperCase(Locale.ROOT);
        if (upper.startsWith("LPA%3A") || upper.startsWith("1%24")) {
            try {
                value = URLDecoder.decode(value, StandardCharsets.UTF_8.name()).trim();
                upper = value.toUpperCase(Locale.ROOT);
            } catch (Exception ignored) {
                return null;
            }
        }
        if (upper.startsWith("LPA:")) {
            value = "LPA:" + value.substring(4).trim();
        } else if (value.startsWith("1$")) {
            value = "LPA:" + value;
        } else {
            return null;
        }
        // Reject control characters or whitespace inside activation codes.
        for (int i = 0; i < value.length(); i++) {
            char c = value.charAt(i);
            if (c < 0x20 || c == 0x7F) {
                return null;
            }
        }
        String payload = value.substring(4);
        String[] parts = payload.split("\\$", -1);
        if (parts.length < 2 || !"1".equals(parts[0])) {
            return null;
        }
        String smdpHost = parts[1].trim();
        if (smdpHost.isEmpty() || smdpHost.contains("/") || smdpHost.contains(" ")) {
            return null;
        }
        return value;
    }
}
