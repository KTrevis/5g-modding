#ifndef _GNU_SOURCE
#define _GNU_SOURCE
#endif
#include "../host/report_signal.h"
#include <stdio.h>
#include <string.h>

int main(void)
{
    static const char header[] = "Linux\nfault-00\n42 1 2 3 parcel\n";
    static const struct {
        int sig, code;
        const char *suffix;
    } cases[] = {
        {SIGBUS, BUS_ADRALN, "-adraln"},
        {SIGBUS, BUS_ADRERR, "-adrerr"},
        {SIGBUS, BUS_OBJERR, "-objerr"},
#ifdef BUS_MCEERR_AR
        {SIGBUS, BUS_MCEERR_AR, "-mce"},
        {SIGBUS, BUS_MCEERR_AO, "-mce"},
#endif
        {SIGBUS, SI_TKILL, "-sent"},
        {SIGBUS, SI_USER, "-sent"},
        {SIGBUS, SI_QUEUE, "-sent"},
        {SIGBUS, 987654, "-other"},
        {SIGSEGV, SEGV_MAPERR, ""},
    };
    for (unsigned i = 0; i < sizeof cases / sizeof *cases; i++) {
        siginfo_t info = {.si_code = cases[i].code};
        char out[128], expected[128];
        int n = report_signal_header(out, header, sizeof header - 1, sizeof "Linux\nfault-" - 1,
                                     cases[i].sig, &info);
        int size = snprintf(expected, sizeof expected, "Linux\nfault-%02d%s\n42 1 2 3 parcel\n",
                            cases[i].sig, cases[i].suffix);
        if (n != size || memcmp(out, expected, size)) {
            fprintf(stderr, "Unexpected header for signal %d code %d\n", cases[i].sig, info.si_code);
            return 1;
        }
    }
    return 0;
}
