import { Room, RoomEvent } from 'livekit-client'

const liveKitUrl = import.meta.env.VITE_LIVEKIT_URL

export interface LiveKitConfig {
  url: string
}

export class LiveKitService {
  private static config: LiveKitConfig = {
    url: liveKitUrl || ''
  }

  static isConfigured(): boolean {
    return !!this.config.url
  }

  static getConfig(): LiveKitConfig {
    return this.config
  }

  static async createRoom(roomName: string): Promise<string> {
    if (!this.isConfigured()) {
      throw new Error('LiveKit is not configured')
    }

    // In production, this should be done server-side
    // For now, we'll return the room name directly
    return roomName
  }

  static async joinRoom(
    roomName: string,
    participantName: string,
    token: string
  ): Promise<Room> {
    void roomName
    const room = new Room({
      audioCaptureDefaults: {
        autoGainControl: true,
        echoCancellation: true,
        noiseSuppression: true
      },
      videoCaptureDefaults: {
        resolution: { width: 1280, height: 720 }
      }
    })

    try {
      await room.connect(this.config.url, token, {
        autoSubscribe: true
      })

      room.on(RoomEvent.TrackSubscribed, (track) => {
        console.log('Track subscribed:', track.kind)
      })

      room.on(RoomEvent.TrackUnsubscribed, (track) => {
        console.log('Track unsubscribed:', track.kind)
      })

      room.localParticipant.setMetadata(JSON.stringify({ name: participantName }))

      return room
    } catch (error) {
      console.error('Failed to join room:', error)
      throw error
    }
  }

  static async leaveRoom(room: Room): Promise<void> {
    await room.disconnect()
  }

  static async generateToken(
    roomName: string,
    participantName: string
  ): Promise<string> {
    void roomName
    void participantName
    // In production, this should be done server-side using the API secret
    // For development, you may need to implement a token generation endpoint
    // or use a temporary token from LiveKit dashboard

    // For now, this is a placeholder - you'll need to implement
    // server-side token generation or use LiveKit's token API
    throw new Error('Token generation requires server-side implementation')
  }
}
