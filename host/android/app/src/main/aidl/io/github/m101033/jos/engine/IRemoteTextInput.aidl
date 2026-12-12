package io.github.m101033.jos.engine;

interface IRemoteTextInput {
    int commit(int displayId, int uid, String packageName, String text);
}
