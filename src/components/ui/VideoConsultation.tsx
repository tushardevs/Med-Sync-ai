import { useState, useEffect, useRef, useCallback } from 'react'
import { Room, RoomEvent, Track } from 'livekit-client'
import { Video, VideoOff, Mic, MicOff, PhoneOff } from 'lucide-react'
 
interface VideoConsultationProps {
  roomName: string
  participantName: string
  onEnd?: () => void
}
 
export function VideoConsultation({ roomName, participantName, onEnd }: VideoConsultationProps) {
  const [room, setRoom] = useState<Room | null>(null)
  const [isConnected, setIsConnected] = useState(false)
  const [isMuted, setIsMuted] = useState(false)
  const [isVideoOff, setIsVideoOff] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [isLoading, setIsLoading] = useState(true)
 
  const localVideoRef = useRef<HTMLVideoElement>(null)
  const remoteVideoRef = useRef<HTMLVideoElement>(null)
 
  // Use a ref to hold the room so cleanup can always access the latest value
  // without being a stale closure — this is the key fix for the connect/disconnect race.
  const roomRef = useRef<Room | null>(null)
 
  // Stable refs for props so we don't re-run the effect when they change
  const onEndRef = useRef(onEnd)
  useEffect(() => { onEndRef.current = onEnd }, [onEnd])
 
  useEffect(() => {
    // Guard against React 18 Strict Mode double-invoke and fast re-mounts
    let cancelled = false
 
    async function connect() {
      try {
        setIsLoading(true)
        setError(null)
 
        // --- Token fetch ---
        const supabaseUrl = import.meta.env.VITE_SUPABASE_URL
        const supabaseKey = import.meta.env.VITE_SUPABASE_ANON_KEY
 
        if (!supabaseUrl || !supabaseKey) {
          throw new Error('VITE_SUPABASE_URL or VITE_SUPABASE_ANON_KEY is not set in .env')
        }
 
        const response = await fetch(`${supabaseUrl}/functions/v1/livekit-token`, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${supabaseKey}`,
          },
          body: JSON.stringify({ roomName, participantName }),
        })
 
        // If the effect was cleaned up while we were fetching, bail out
        if (cancelled) return
 
        let data: Record<string, unknown>
        try {
          data = await response.json()
        } catch {
          throw new Error(`Edge Function returned non-JSON (status ${response.status})`)
        }
 
        console.info('[LiveKit] Edge Function response:', { status: response.status, data })
 
        if (!response.ok || typeof data.error === 'string') {
          const msg = typeof data.error === 'string' ? data.error : JSON.stringify(data)
          throw new Error(`Edge Function error (${response.status}): ${msg}`)
        }
 
        const token = data.token
        const url = data.url
 
        if (typeof token !== 'string' || !token) {
          throw new Error(`Edge Function did not return a valid token. Got: ${JSON.stringify(data)}`)
        }
        if (typeof url !== 'string' || !url) {
          throw new Error(`Edge Function did not return a valid url. Got: ${JSON.stringify(data)}`)
        }
 
        // --- Room setup ---
        const newRoom = new Room({
          audioCaptureDefaults: {
            autoGainControl: true,
            echoCancellation: true,
            noiseSuppression: true,
          },
          videoCaptureDefaults: {
            resolution: { width: 1280, height: 720 },
          },
        })
 
        newRoom.on(RoomEvent.TrackSubscribed, (track: Track) => {
          if (track.kind === 'video' && remoteVideoRef.current) {
            track.attach(remoteVideoRef.current)
          } else if (track.kind === 'audio') {
            // Audio: attach to an audio element, not the remote video element
            const audioEl = document.createElement('audio')
            audioEl.autoplay = true
            track.attach(audioEl)
          }
        })
 
        newRoom.on(RoomEvent.TrackUnsubscribed, (track: Track) => {
          track.detach()
        })
 
        newRoom.on(RoomEvent.LocalTrackPublished, (publication) => {
          if (publication.track?.kind === 'video' && localVideoRef.current) {
            publication.track.attach(localVideoRef.current)
          }
        })
 
        newRoom.on(RoomEvent.Connected, () => {
          if (cancelled) return
          setIsConnected(true)
          setIsLoading(false)
          // Attach any tracks already published by the time Connected fires
          newRoom.localParticipant.trackPublications.forEach((pub) => {
            if (pub.track?.kind === 'video' && localVideoRef.current) {
              pub.track.attach(localVideoRef.current)
            }
          })
        })
 
        newRoom.on(RoomEvent.Disconnected, () => {
          if (cancelled) return
          setIsConnected(false)
          onEndRef.current?.()
        })
 
        // --- Connect ---
        await newRoom.connect(url, token)
 
        // Check again — cleanup may have fired while connect() was in flight
        if (cancelled) {
          newRoom.disconnect()
          return
        }
 
        await newRoom.localParticipant.enableCameraAndMicrophone()
 
        if (cancelled) {
          newRoom.disconnect()
          return
        }
 
        // Store in both ref (for cleanup) and state (for UI)
        roomRef.current = newRoom
        setRoom(newRoom)
 
      } catch (err) {
        if (cancelled) return
        console.error('[LiveKit] Failed to initialize room:', err)
        setError(err instanceof Error ? err.message : 'Failed to connect to video room')
        setIsLoading(false)
      }
    }
 
    connect()
 
    return () => {
      cancelled = true
      // Disconnect whatever room was created — ref is always up to date
      if (roomRef.current) {
        roomRef.current.disconnect()
        roomRef.current = null
        setRoom(null)
        setIsConnected(false)
        setIsLoading(true)
      }
    }
  // Only re-run if the actual room identity or participant changes
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [roomName, participantName])
 
  const toggleMute = useCallback(() => {
    if (!room) return
    const next = !isMuted
    room.localParticipant.setMicrophoneEnabled(!next)
    setIsMuted(next)
  }, [room, isMuted])
 
  const toggleVideo = useCallback(() => {
    if (!room) return
    const next = !isVideoOff
    room.localParticipant.setCameraEnabled(!next)
    setIsVideoOff(next)
  }, [room, isVideoOff])
 
  const endCall = useCallback(async () => {
    if (roomRef.current) {
      await roomRef.current.disconnect()
      roomRef.current = null
    }
    onEndRef.current?.()
  }, [])
 
  if (error) {
    return (
      <div className="flex flex-col items-center justify-center h-full bg-gray-900 rounded-lg p-8 gap-4">
        <VideoOff className="w-16 h-16 text-white opacity-50" />
        <p className="text-lg font-semibold text-white">Video Consultation Error</p>
        <p className="text-sm text-white/75 text-center max-w-md">{error}</p>
      </div>
    )
  }
 
  if (isLoading) {
    return (
      <div className="flex items-center justify-center h-full bg-gray-900 rounded-lg">
        <div className="text-center text-white">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-white mx-auto mb-4" />
          <p>Connecting to video room...</p>
        </div>
      </div>
    )
  }
 
  return (
    <div className="relative h-full bg-gray-900 rounded-lg overflow-hidden">
      {/* Remote Video */}
      <video
        ref={remoteVideoRef}
        autoPlay
        playsInline
        className="w-full h-full object-cover"
      />
 
      {/* Local Video (Picture-in-Picture) */}
      <div className="absolute bottom-24 right-4 w-48 h-36 bg-gray-800 rounded-lg overflow-hidden shadow-lg">
        <video
          ref={localVideoRef}
          autoPlay
          playsInline
          muted
          className="w-full h-full object-cover"
        />
      </div>
 
      {/* Controls */}
      <div className="absolute bottom-4 left-1/2 transform -translate-x-1/2 flex gap-2">
        <button
          onClick={toggleMute}
          className={`p-4 rounded-full ${isMuted ? 'bg-red-500' : 'bg-gray-700'} text-white hover:opacity-80 transition`}
        >
          {isMuted ? <MicOff /> : <Mic />}
        </button>
        <button
          onClick={toggleVideo}
          className={`p-4 rounded-full ${isVideoOff ? 'bg-red-500' : 'bg-gray-700'} text-white hover:opacity-80 transition`}
        >
          {isVideoOff ? <VideoOff /> : <Video />}
        </button>
        <button
          onClick={endCall}
          className="p-4 rounded-full bg-red-500 text-white hover:bg-red-600 transition"
        >
          <PhoneOff />
        </button>
      </div>
 
      {/* Participant Info */}
      <div className="absolute top-4 left-4 bg-black/50 px-4 py-2 rounded-lg">
        <p className="text-white text-sm font-medium">{participantName}</p>
        <p className="text-white/70 text-xs">{roomName}</p>
      </div>
 
      {/* Connection Status */}
      <div className="absolute top-4 right-4 flex items-center gap-2 bg-black/50 px-3 py-1 rounded-full">
        <div className={`w-2 h-2 rounded-full ${isConnected ? 'bg-green-500' : 'bg-red-500'}`} />
        <span className="text-white text-xs">{isConnected ? 'Connected' : 'Disconnected'}</span>
      </div>
    </div>
  )
}
