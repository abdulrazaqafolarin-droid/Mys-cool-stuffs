package com.myschool.reusable.feature;

import android.content.Context;

import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.SessionManager;

/**
 * Activation-code feature. The original screen (ActivationCodeActivity) only
 * validated the code, marked the local user activated, and refreshed branding.
 */
public class ActivationRepository {

    private final AuthRepository auth;

    public ActivationRepository(Context context) {
        this.auth = new AuthRepository(context);
    }

    public ApiResponse activate(String code) {
        return auth.validateActivationCode(code, null);
    }

    public boolean isActivated() {
        return SessionManager.get().isAccountActivated();
    }
}
