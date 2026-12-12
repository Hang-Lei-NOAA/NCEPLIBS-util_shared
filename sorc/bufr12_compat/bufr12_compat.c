/**
 * @file
 * @brief Compatibility entry points for building cwordsh and debufr
 * with NCEPLIBS-bufr >= 12.
 *
 * Before bufr 12, cobfl(), ccbfl(), crbmg() and cwbmg() were called
 * with Fortran conventions (trailing underscore, all arguments passed
 * by reference). bufr 12 provides them as plain C functions, so these
 * wrappers supply the old names for cwordsh.f, fdebufr.f and
 * cdebufr.c (compiled with -DUNDERSCORE).
 */
#include <stddef.h>

void cobfl(char *bfl, char io);
void ccbfl(void);
void crbmg(char *bmg, int mxmb, int *nmb, int *iret);
void cwbmg(char *bmg, int nmb, int *iret);

/** Open a BUFR file; called as CALL COBFL(FILE, IO) from Fortran or
 * as cobfl(file, &io) from cdebufr.c. Hidden Fortran lengths are not
 * needed: the file name is blank- or null-terminated as before. */
void cobfl_(char *bfl, char *io)
{
    cobfl(bfl, *io);
}

/** Close all BUFR files opened by cobfl_(). */
void ccbfl_(void)
{
    ccbfl();
}

/** Read the next BUFR message; called from Fortran as
 * CALL CRBMG(BMG, MXMB, NMB, IRET). The hidden length argument for
 * BMG is not needed. */
void crbmg_(char *bmg, int *mxmb, int *nmb, int *iret, size_t bmg_len)
{
    (void)bmg_len;
    crbmg(bmg, *mxmb, nmb, iret);
}

/** Write a BUFR message; called from Fortran as
 * CALL CWBMG(BMG, NMB, IRET). */
void cwbmg_(char *bmg, int *nmb, int *iret, size_t bmg_len)
{
    (void)bmg_len;
    cwbmg(bmg, *nmb, iret);
}
