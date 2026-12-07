// CREval.cpp : Defines the entry point for the CREval console application.
//
// CREval reuses the CheckOrders engine: it checks the orders, applies them in
// the same sequence as CheckOrders, and saves the resulting CR with the next
// turn number (input turn + 1).

#include "stdafx.h"
#include "CREval.h"

#ifdef _DEBUG
#define new DEBUG_NEW
#undef THIS_FILE
static char THIS_FILE[] = __FILE__;
#endif

/////////////////////////////////////////////////////////////////////////////
// The one and only application object

CWinApp theApp;

int _tmain(int argc, TCHAR* argv[], TCHAR* envp[])
{
    int nRetCode = 0;

    if (!AfxWinInit(::GetModuleHandle(NULL), NULL, ::GetCommandLine(), 0))
    {
        std::cerr << _T("Fatal Error: MFC initialization failed") << std::endl;
        nRetCode = 1;
    }
    else
    {
        nRetCode = evaluateOrders(argc, argv);
    }

    return nRetCode;
}
