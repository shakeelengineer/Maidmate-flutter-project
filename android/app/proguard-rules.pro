# Stripe SDK - Prevent R8 from removing required classes
-keep class com.stripe.android.pushProvisioning.** { *; }
-dontwarn com.stripe.android.pushProvisioning.**

# Keep Stripe SDK models and activities
-keep class com.stripe.android.** { *; }
-dontwarn com.stripe.android.**
