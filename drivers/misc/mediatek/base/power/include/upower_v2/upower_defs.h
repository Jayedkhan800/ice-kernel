/* SPDX-License-Identifier: GPL-2.0 */
/*
 * Stub definitions for unified power module  
 * Missing device-specific configuration
 */

#ifndef UPOWER_DEFS_H
#define UPOWER_DEFS_H

/* Stub defines for missing upower configuration */
#define NR_UPOWER_DEGREE 4
#define NR_UPOWER_CSTATES 1
#define NR_UPOWER_BANK 2
#define UPOWER_OPP_NUM 16

/* Stub enumeration */
enum upower_bank {
	UPOWER_BANK_LL = 0,
	UPOWER_BANK_L = 1,
	UPOWER_BANK_CCI = 2,
};

enum upower_dtype {
	UPOWER_DYN = 0,
	UPOWER_DISP = 1,
};

#endif
