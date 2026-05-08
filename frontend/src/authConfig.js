import { LogLevel } from "@azure/msal-browser";

/**
 * CONFIGURATION FOR CORPORATE DEPLOYMENT
 */
export const msalConfig = {
    auth: {
        clientId: "ef8c8368-c7bf-4a2e-b204-070aa4100256", 
        authority: "https://login.microsoftonline.com/251c8343-663c-4ab5-996e-8bf8e88aca58",
        
        // ADJUSTMENT: Use the full subpath for redirect, not just origin
        redirectUri: window.location.origin + window.location.pathname,
        
        navigateToLoginRequestUrl: true, 
        validateAuthority: true, 
    },
    cache: {
        // sessionStorage is best for corporate shared workstations
        cacheLocation: "sessionStorage", 
        storeAuthStateInCookie: false,
    },
    system: {
        loggerOptions: {
            loggerCallback: (level, message, containsPii) => {
                if (containsPii) return; 
                switch (level) {
                    case LogLevel.Error:
                        console.error(message);
                        return;
                    default:
                        return;
                }
            },
            piiLoggingEnabled: false,
            logLevel: LogLevel.Error,
        }
    }
};

export const loginRequest = {
    // Ensure this scope exactly matches your Azure App Registration -> Expose an API
    scopes: ["api://2c51c622-567f-41cc-b46c-1a1ace37c0ed/Pipeline.Access"]
};