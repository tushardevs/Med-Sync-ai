import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { AccessToken } from 'https://esm.sh/livekit-server-sdk@2.13.3'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  // Handle CORS preflight requests
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const { roomName, participantName } = await req.json()

    if (typeof roomName !== 'string' || typeof participantName !== 'string' || !roomName.trim() || !participantName.trim()) {
      return new Response(
        JSON.stringify({ error: 'roomName and participantName are required' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Get LiveKit credentials from environment variables
    const liveKitUrl = Deno.env.get('LIVEKIT_URL') || ''
    const liveKitApiKey = Deno.env.get('LIVEKIT_API_KEY') || ''
    const liveKitApiSecret = Deno.env.get('LIVEKIT_API_SECRET') || ''

    if (!liveKitUrl || !liveKitApiKey || !liveKitApiSecret) {
      return new Response(
        JSON.stringify({ error: 'LiveKit credentials not configured' }),
        { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    if (!liveKitUrl.startsWith('wss://')) {
      return new Response(
        JSON.stringify({ error: 'LIVEKIT_URL must start with wss:// and match your LiveKit Cloud project URL' }),
        { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Create access token
    const token = new AccessToken(liveKitApiKey, liveKitApiSecret, {
      identity: participantName.trim(),
      name: participantName.trim(),
    })

    token.addGrant({
      room: roomName.trim(),
      roomJoin: true,
      canPublish: true,
      canSubscribe: true,
    })

    const jwt = await token.toJwt()
    const liveKitHost = new URL(liveKitUrl).host

    return new Response(
      JSON.stringify({
        token: jwt,
        url: liveKitUrl,
        diagnostics: {
          liveKitHost,
          apiKeyPrefix: liveKitApiKey.slice(0, 6),
          roomName: roomName.trim(),
          participantName: participantName.trim(),
        },
      }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to generate LiveKit token'

    return new Response(
      JSON.stringify({ error: message }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )
  }
})
