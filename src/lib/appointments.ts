import { supabase } from './supabase'
import type { Json } from './supabase'

// Simple UUID generator
const generateUUID = (): string => {
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
    const r = Math.random() * 16 | 0
    const v = c === 'x' ? r : (r & 0x3 | 0x8)
    return v.toString(16)
  })
}

export interface Appointment {
  id?: string
  patient_id: string
  doctor_id: string
  scheduled_at: string
  duration_minutes: number
  status: 'scheduled' | 'in_progress' | 'completed' | 'cancelled'
  livekit_room?: string
  notes?: string
  metadata?: Json
}

export interface AvailableDoctor {
  user_id: string
  specialty: string
  languages: string[]
  license_number: string | null
  profile_data: Json
  is_verified: boolean
  created_at: string
  updated_at: string
  users: {
    name: string
    email: string
  }
}

export class AppointmentService {
  static async createAppointment(appointment: Omit<Appointment, 'id'>): Promise<Appointment> {
    // Generate a unique room name for LiveKit
    const livekitRoom = `appointment-${generateUUID()}`

    const { data, error } = await supabase
      .from('appointments')
      .insert({
        ...appointment,
        livekit_room: livekitRoom,
        status: 'scheduled'
      })
      .select()
      .single()

    if (error) throw error
    return data
  }

  static async getAppointments(userId: string, role: 'patient' | 'doctor'): Promise<Appointment[]> {
    const column = role === 'patient' ? 'patient_id' : 'doctor_id'
    
    const { data, error } = await supabase
      .from('appointments')
      .select(`
        *,
        ${role === 'patient' ? 'doctor:users!appointments_doctor_id_fkey(name)' : 'patient:users!appointments_patient_id_fkey(name)'}
      `)
      .eq(column, userId)
      .order('scheduled_at', { ascending: true })

    if (error) throw error
    return data || []
  }

  static async updateAppointmentStatus(
    appointmentId: string,
    status: Appointment['status']
  ): Promise<void> {
    const { error } = await supabase
      .from('appointments')
      .update({ status })
      .eq('id', appointmentId)

    if (error) throw error
  }

  static async getAvailableDoctors(): Promise<AvailableDoctor[]> {
    // Fetch doctors
    const { data: doctors, error: doctorsError } = await supabase
      .from('doctors')
      .select('*')
      .eq('is_verified', true)

    if (doctorsError) {
      console.error('Error fetching doctors:', doctorsError)
      throw doctorsError
    }

    if (!doctors || doctors.length === 0) {
      return []
    }

    // Fetch users separately
    const userIds = doctors.map(d => d.user_id)
    const { data: users, error: usersError } = await supabase
      .from('users')
      .select('id, name, email')
      .in('id', userIds)

    if (usersError) {
      console.error('Error fetching users:', usersError)
      throw usersError
    }

    // Join doctors with users
    const userMap = new Map(users?.map(u => [u.id, u]) || [])
    return doctors.map(doctor => ({
      ...doctor,
      users: userMap.get(doctor.user_id) || { name: 'Unknown Doctor', email: '' }
    }))
  }

  static async getAppointmentById(appointmentId: string): Promise<Appointment | null> {
    const { data, error } = await supabase
      .from('appointments')
      .select('*')
      .eq('id', appointmentId)
      .single()

    if (error) throw error
    return data
  }
}
