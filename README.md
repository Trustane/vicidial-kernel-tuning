# Linux UDP settings for VICIdial and Asterisk: clean audio at higher call counts

A small set of kernel settings that let one VICIdial server carry more concurrent calls with clean audio.
They are the settings [Trustane](https://trustane.com) installs on every VICIdial server it builds.

## What we measured

In our load test of 30 October 2026, the first errors on every server size came from the Linux kernel's UDP
receive buffers, not from Asterisk and not from the CPU. The stock buffers are small for hundreds of RTP streams
arriving at once, so the kernel dropped voice packets while the CPU still had room.

The same 8 vCPU server, the same ramp, before and after these settings:

| Concurrent calls | UDP drops before | RTP loss before | UDP drops after | RTP loss after | CPU |
|---|---|---|---|---|---|
| about 68 | 0 | 0% | 0 | 0% | 14% |
| about 176 | 1,190 | 0.385% | 0 | 0% | 48% |
| about 293 | 8,320 | 2.31% | 0 | 0% | 94% |

How the test ran: Hetzner dedicated vCPU, Ubuntu 24.04, Asterisk 22.5.1, VICIdial from SVN, a RATIO campaign at dial
level 1.2 to remote agents, G.711 u-law with no transcoding, recording off, no answering machine detection. Loss is
read from Asterisk's own RTCP figures (`pjsip show channelstats`), drops from the kernel's UDP counters.

These are lab numbers from synthetic calls. Recording, answering machine detection, transcoding and real browser
agents all take capacity, so a working floor will carry fewer calls.

The full method and every run: [How many calls can one VICIdial server carry? We measured it](https://trustane.com/blog/vicidial-concurrent-calls-per-server).

## What is in here

| File | What it does |
|---|---|
| `99-vicidial-rtp.conf` | Larger UDP buffers and a longer receive queue (sysctl) |
| `vicidial-rps.sh` | Spreads the network card's receive work across all CPUs (RPS) |
| `vicidial-rps.service` | Runs that script at every boot, because RPS is lost at reboot |
| `install.sh` | Installs the three files and applies them now |

## Install

```bash
git clone https://github.com/Trustane/vicidial-kernel-tuning.git
cd vicidial-kernel-tuning
sudo ./install.sh
```

No restart of Asterisk is needed. Every value is a ceiling or a limit, not a reservation, so the settings are safe
on a small server too.

## Check that it works

Watch the kernel's UDP drop counters while the server is busy. They should stay still:

```bash
nstat -az UdpRcvbufErrors UdpInErrors
```

In Asterisk, `pjsip show channelstats` shows the packet loss of each live call.

## Undo

```bash
sudo rm /etc/sysctl.d/99-vicidial-rtp.conf /usr/local/sbin/vicidial-rps.sh /etc/systemd/system/vicidial-rps.service
sudo reboot
```

## License

MIT. Use it on any server.

VICIdial is a registered trademark of Matthew L. Florell. Trustane is an independent host, not affiliated with or
endorsed by the VICIdial Group.
