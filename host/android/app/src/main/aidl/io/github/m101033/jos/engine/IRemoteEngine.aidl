package io.github.m101033.jos.engine;

import android.os.Bundle;
import android.os.IBinder;
import io.github.m101033.jos.engine.IRemoteEngineListener;
import io.github.m101033.jos.engine.IRemoteTextInput;

interface IRemoteEngine {
    int getProtocolVersion();
    int getUid();
    void attach(IBinder owner, IRemoteEngineListener listener, IRemoteTextInput textInput);
    Bundle execute(String command);
}
