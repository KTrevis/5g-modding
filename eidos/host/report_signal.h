#pragma once
#include <signal.h>

/* Called from a fatal signal handler. Only emit fixed labels, never si_addr,
 * sender details or arbitrary signal payloads. */
static inline const char *report_signal_suffix(int sig, const siginfo_t *info)
{
#ifdef __linux__
    if (sig == SIGBUS && info) {
        switch (info->si_code) {
        case BUS_ADRALN: return "-adraln";
        case BUS_ADRERR: return "-adrerr";
        case BUS_OBJERR: return "-objerr";
#ifdef BUS_MCEERR_AR
        case BUS_MCEERR_AR:
        case BUS_MCEERR_AO: return "-mce";
#endif
        case SI_USER:
        case SI_QUEUE:
        case SI_TKILL: return "-sent";
        default: return "-other";
        }
    }
#else
    (void)sig;
    (void)info;
#endif
    return "";
}

/* The caller reserves space for the longest suffix (seven bytes). */
static inline int report_signal_header(char *record, const char *text, int length, int digits,
                                       int sig, const siginfo_t *info)
{
    int n = 0;
    for (; n < digits; n++)
        record[n] = text[n];
    record[n++] = '0' + sig / 10;
    record[n++] = '0' + sig % 10;
    const char *suffix = report_signal_suffix(sig, info);
    while (*suffix)
        record[n++] = *suffix++;
    for (int j = digits + 2; j < length; j++)
        record[n++] = text[j];
    return n;
}
