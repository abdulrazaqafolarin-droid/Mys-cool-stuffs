package com.myschool.reusable.core;

import java.util.regex.Pattern;

/** Validation rules used by the login, register, activation and profile screens. */
public final class Validation {

    private Validation() {}

    private static final Pattern EMAIL = Pattern.compile(
            "^[_A-Za-z0-9-\\+]+(\\.[_A-Za-z0-9-]+)*@[A-Za-z0-9-]+(\\.[A-Za-z0-9]+)*(\\.[A-Za-z]{2,})$");

    public static boolean isEmail(String email) {
        return email != null && EMAIL.matcher(email).matches();
    }

    public static boolean isUsername(String username) {
        return username != null && username.trim().length() >= 3;
    }

    public static boolean isPassword(String password) {
        return password != null && password.length() >= 4;
    }

    public static boolean isActivationCode(String code) {
        return code != null && code.trim().length() >= 4;
    }

    public static boolean isPhone(String phone) {
        if (phone == null) return false;
        String digits = phone.replaceAll("[^0-9]", "");
        return digits.length() >= 7 && digits.length() <= 15;
    }
}
