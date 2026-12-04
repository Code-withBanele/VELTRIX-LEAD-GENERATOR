export default {
  fetch(request: Request) {
    if (request.method !== 'GET') {
      return Response.json(
        { error: { code: 'METHOD_NOT_ALLOWED', message: 'Use GET for this endpoint.' } },
        { status: 405, headers: { allow: 'GET' } },
      );
    }

    return Response.json({
      status: 'ok',
      service: 'veltrix-api',
      timestamp: new Date().toISOString(),
    });
  },
};
