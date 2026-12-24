// Discord's messages: a kind and a length (four bytes each, smallest byte first), then JSON.
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

namespace ClaudePresence;

internal static class Op
{
    public const uint Handshake = 0, Frame = 1, Close = 2, Ping = 3, Pong = 4;
}

internal readonly struct Frame
{
    public Frame(uint kind, byte[] body) { Kind = kind; Body = body; }
    public uint Kind { get; }
    public byte[] Body { get; }
    public IDictionary<string, object?> Read() => Json.ReadObject(Encoding.UTF8.GetString(Body));
}

/// <summary>Collects received bytes and hands out whole messages.</summary>
internal sealed class Frames
{
    public const int MaxMessage = 1024 * 1024;
    private const int Header = 8;
    private byte[] rest = Array.Empty<byte>();

    public static byte[] Encode(uint kind, object body) => EncodeRaw(kind, Encoding.UTF8.GetBytes(Json.Write(body)));

    public static byte[] EncodeRaw(uint kind, byte[] body)
    {
        var bytes = new byte[Header + body.Length];
        WriteNumber(bytes, 0, kind);
        WriteNumber(bytes, 4, (uint)body.Length);
        Buffer.BlockCopy(body, 0, bytes, Header, body.Length);
        return bytes;
    }

    public List<Frame> Add(byte[] bytes, int count)
    {
        var all = new byte[rest.Length + count];
        Buffer.BlockCopy(rest, 0, all, 0, rest.Length);
        Buffer.BlockCopy(bytes, 0, all, rest.Length, count);

        var frames = new List<Frame>();
        var start = 0;
        while (all.Length - start >= Header)
        {
            var length = ReadNumber(all, start + 4);
            if (length > MaxMessage) throw new InvalidDataException("Discord sent a message that is too big");
            if (all.Length - start - Header < length) break;
            var body = new byte[length];
            Buffer.BlockCopy(all, start + Header, body, 0, body.Length);
            frames.Add(new Frame(ReadNumber(all, start), body));
            start += Header + body.Length;
        }
        rest = new byte[all.Length - start];
        Buffer.BlockCopy(all, start, rest, 0, rest.Length);
        return frames;
    }

    private static uint ReadNumber(byte[] bytes, int at) =>
        bytes[at] | (uint)bytes[at + 1] << 8 | (uint)bytes[at + 2] << 16 | (uint)bytes[at + 3] << 24;

    private static void WriteNumber(byte[] bytes, int at, uint number)
    {
        for (var i = 0; i < 4; i++) bytes[at + i] = (byte)(number >> 8 * i);
    }
}
