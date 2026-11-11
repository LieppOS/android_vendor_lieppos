package com.tinydisplay;

import android.content.Context;
import android.util.AttributeSet;

import androidx.preference.Preference;
import androidx.preference.PreferenceViewHolder;

/**
 * Live mirror of the rear screen, laid out like a Settings illustration
 * (centred, no title row). Tap / swipe on it to control the rear screen.
 */
public class RearPreviewPreference extends Preference {
    private SubScreenMirrorView mMirror;
    private byte[] mLastFrame;

    public RearPreviewPreference(Context context, AttributeSet attrs) {
        super(context, attrs);
        setLayoutResource(R.layout.preference_rear_preview);
        setSelectable(false);
        setPersistent(false);
    }

    @Override
    public void onBindViewHolder(PreferenceViewHolder holder) {
        super.onBindViewHolder(holder);
        holder.setDividerAllowedAbove(false);
        holder.setDividerAllowedBelow(false);
        mMirror = (SubScreenMirrorView) holder.findViewById(R.id.mirror);
        if (mLastFrame != null) mMirror.update(mLastFrame);
    }

    void update(byte[] frame) {
        mLastFrame = frame;
        SubScreenMirrorView m = mMirror;
        if (m != null) m.update(frame);
    }
}
