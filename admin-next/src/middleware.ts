import { NextResponse } from 'next/server';
import type { NextRequest } from 'next/request';

/**
 * Enterprise Next.js Middleware
 * Handles route protection and session validation
 */
export function middleware(request: NextRequest) {
  const { pathname } = request.nextUrl;
  
  // Public paths
  if (pathname === '/login' || pathname.startsWith('/_next') || pathname === '/favicon.ico') {
    return NextResponse.next();
  }

  // Check for auth cookie/session (assuming we store it in a cookie for easier middleware access)
  // In a real prod app, you might use NextAuth.js or a custom cookie sync.
  // For now, I'll rely on a basic check as a placeholder for the guard.
  const hasAuth = request.cookies.get('auth-session');

  if (!hasAuth && !pathname.startsWith('/login')) {
    // Redirect to login if not authenticated
    return NextResponse.redirect(new URL('/login', request.url));
  }

  return NextResponse.next();
}

export const config = {
  matcher: ['/((?!api|_next/static|_next/image|favicon.ico).*)'],
};
