// CREval.h: interface for the CREval program.
//
//////////////////////////////////////////////////////////////////////

#if !defined(AFX_CREVAL_H__3C9A0D4E_6B7A_4F5C_9E0A_2D8B7C1F4A63__INCLUDED_)
#define AFX_CREVAL_H__3C9A0D4E_6B7A_4F5C_9E0A_2D8B7C1F4A63__INCLUDED_

#if _MSC_VER > 1000
#pragma once
#endif // _MSC_VER > 1000

// Runs the CheckOrders validation and order sequence, applies the checked
// orders, then writes the report for the next turn.
int evaluateOrders(int argc, char *argv[]);

#endif // !defined(AFX_CREVAL_H__3C9A0D4E_6B7A_4F5C_9E0A_2D8B7C1F4A63__INCLUDED_)
