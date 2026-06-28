import React, { useState, useEffect, useCallback } from 'react'
import type { User } from '@supabase/supabase-js'
import { motion } from 'framer-motion'
import {
  Users,
  Calendar,
  FileText,
  Activity,
  Brain,
  Video,
  Mic,
  MicOff,
  LogOut,
  RefreshCw,
  Clock,
  CheckCircle,
  XCircle,
  PhoneOff,
  Stethoscope,
  TrendingUp,
  AlertCircle,
  ChevronRight,
} from 'lucide-react'
import { Button } from '../ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '../ui/card'
import { supabase } from '../../lib/supabase'
 
const VideoConsultation = React.lazy(() =>
  import('../ui/VideoConsultation').then((module) => ({ default: module.VideoConsultation }))
)
 
interface DoctorDashboardProps {
  user: User
}
 
interface DoctorAppointment {
  id: string
  scheduled_at: string
  status: 'scheduled' | 'in_progress' | 'completed' | 'cancelled'
  notes: string | null
  patient_id: string
  livekit_room: string | null
  patients?: {
    users?: { name: string; email: string }
    dob?: string
    gender?: string
  }
}
 
const STATUS_STYLES: Record<string, string> = {
  scheduled: 'bg-blue-100 text-blue-800',
  in_progress: 'bg-green-100 text-green-800',
  completed: 'bg-gray-100 text-gray-600',
  cancelled: 'bg-red-100 text-red-700',
}
 
export function DoctorDashboard({ user }: DoctorDashboardProps) {
  const [activeTab, setActiveTab] = useState('consultations')
  const [isListening, setIsListening] = useState(false)
  const [aiSuggestions, setAiSuggestions] = useState<string[]>([])
  const [appointments, setAppointments] = useState<DoctorAppointment[]>([])
  const [activeConsultation, setActiveConsultation] = useState<DoctorAppointment | null>(null)
  const [doctorName, setDoctorName] = useState('')
  const [isLoading, setIsLoading] = useState(true)
  const [isRefreshing, setIsRefreshing] = useState(false)
 
  const loadDoctorData = useCallback(async (silent = false) => {
    if (!silent) setIsLoading(true)
    else setIsRefreshing(true)
 
    try {
      const { data: doctorUserData } = await supabase
        .from('users')
        .select('name')
        .eq('id', user.id)
        .single()
 
      setDoctorName(doctorUserData?.name || user.user_metadata?.name || user.email || '')
 
      const { data: apptData, error: apptError } = await supabase
        .from('appointments')
        .select('id, scheduled_at, status, notes, livekit_room, patient_id')
        .eq('doctor_id', user.id)
        .order('scheduled_at', { ascending: true })
 
      if (apptError) throw apptError
      if (!apptData || apptData.length === 0) {
        setAppointments([])
        return
      }
 
      const patientIds = [...new Set(apptData.map((a) => a.patient_id))]
 
      const [{ data: users }, { data: patients }] = await Promise.all([
        supabase.from('users').select('id, name, email').in('id', patientIds),
        supabase.from('patients').select('user_id, dob, gender').in('user_id', patientIds),
      ])
 
      const userMap = new Map(users?.map((u) => [u.id, u]) || [])
      const patientMap = new Map(patients?.map((p) => [p.user_id, p]) || [])
 
      setAppointments(
        apptData.map((apt) => ({
          ...apt,
          patients: {
            users: userMap.get(apt.patient_id) || { name: 'Unknown Patient', email: '' },
            ...patientMap.get(apt.patient_id),
          },
        }))
      )
    } catch (err) {
      console.error('Error loading doctor data:', err)
    } finally {
      setIsLoading(false)
      setIsRefreshing(false)
    }
  }, [user.id, user.email, user.user_metadata?.name])
 
  useEffect(() => {
    loadDoctorData()
  }, [loadDoctorData])
 
  const handleSignOut = async () => {
    await supabase.auth.signOut()
  }
 
  const startAIListening = () => {
    setIsListening(true)
    setTimeout(() => {
      setAiSuggestions([
        'Consider checking blood pressure',
        'Recommend chest X-ray based on symptoms',
        'Suggest follow-up in 2 weeks',
        'Review current medications for interactions',
      ])
      setIsListening(false)
    }, 3000)
  }
 
  const canJoinAppointment = (appointment: DoctorAppointment) => {
    if (appointment.status === 'in_progress') return true
    if (appointment.status !== 'scheduled') return false
    const t = new Date(appointment.scheduled_at).getTime()
    const now = Date.now()
    return now >= t - 15 * 60 * 1000 && now <= t + 2 * 60 * 60 * 1000
  }
 
  const joinConsultation = async (appointment: DoctorAppointment) => {
    if (!appointment.livekit_room) {
      alert('This appointment does not have a video room yet.')
      return
    }
    if (!canJoinAppointment(appointment)) {
      alert('The consultation room opens 15 minutes before the appointment time.')
      return
    }
    if (appointment.status === 'scheduled') {
      const { error } = await supabase
        .from('appointments')
        .update({ status: 'in_progress' })
        .eq('id', appointment.id)
      if (error) {
        console.error('Error starting appointment:', error)
        alert('Could not start the consultation. Please try again.')
        return
      }
    }
    setActiveConsultation({ ...appointment, status: 'in_progress' })
    setActiveTab('consultations')
    loadDoctorData(true)
  }
 
  const endConsultation = () => {
    setActiveConsultation(null)
    loadDoctorData(true)
  }
 
  const tabs = [
    { id: 'consultations', label: 'Live Consults', icon: Video },
    { id: 'appointments', label: 'Appointments', icon: Calendar },
    { id: 'patients', label: 'Patients', icon: Users },
    { id: 'ai-assistant', label: 'AI Assistant', icon: Brain },
    { id: 'reports', label: 'Reports', icon: FileText },
  ]
 
  const totalAppts = appointments.length
  const completedAppts = appointments.filter((a) => a.status === 'completed').length
  const pendingAppts = appointments.filter((a) => a.status === 'scheduled').length
  const inProgressAppts = appointments.filter((a) => a.status === 'in_progress').length
 
  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 via-indigo-50 to-purple-50">
      {/* ── Top Header Bar ── */}
      <header className="sticky top-0 z-30 bg-white/80 backdrop-blur border-b border-gray-200 shadow-sm">
        <div className="max-w-7xl mx-auto px-4 py-3 flex items-center justify-between gap-4">
          {/* Brand + Doctor name */}
          <div className="flex items-center gap-3 min-w-0">
            <div className="w-9 h-9 rounded-xl bg-gradient-to-br from-blue-600 to-purple-600 flex items-center justify-center shrink-0">
              <Stethoscope className="w-5 h-5 text-white" />
            </div>
            <div className="min-w-0">
              <p className="text-xs text-gray-500 leading-none">MedSync AI</p>
              <p className="font-semibold text-gray-800 truncate">
                Dr. {doctorName || user.email}
              </p>
            </div>
          </div>
 
          {/* Right controls */}
          <div className="flex items-center gap-2 shrink-0">
            {activeConsultation && (
              <span className="hidden sm:flex items-center gap-1.5 text-xs font-medium text-green-700 bg-green-100 px-3 py-1.5 rounded-full">
                <span className="w-2 h-2 rounded-full bg-green-500 animate-pulse" />
                Consultation active
              </span>
            )}
            <Button
              variant="outline"
              size="sm"
              onClick={() => loadDoctorData(true)}
              disabled={isRefreshing}
              className="rounded-xl border-2"
            >
              <RefreshCw className={`w-4 h-4 ${isRefreshing ? 'animate-spin' : ''}`} />
              <span className="hidden sm:inline ml-1.5">Refresh</span>
            </Button>
            <Button
              variant="outline"
              size="sm"
              onClick={handleSignOut}
              className="rounded-xl border-2 text-red-600 border-red-200 hover:bg-red-50"
            >
              <LogOut className="w-4 h-4" />
              <span className="hidden sm:inline ml-1.5">Sign Out</span>
            </Button>
          </div>
        </div>
 
        {/* Tab navigation */}
        <div className="max-w-7xl mx-auto px-4 pb-0 flex gap-1 overflow-x-auto scrollbar-hide">
          {tabs.map((tab) => (
            <button
              key={tab.id}
              onClick={() => setActiveTab(tab.id)}
              className={`flex items-center gap-1.5 px-4 py-2.5 text-sm font-medium whitespace-nowrap border-b-2 transition-colors ${
                activeTab === tab.id
                  ? 'border-blue-600 text-blue-600'
                  : 'border-transparent text-gray-500 hover:text-gray-700'
              }`}
            >
              <tab.icon className="w-4 h-4" />
              {tab.label}
              {tab.id === 'consultations' && inProgressAppts > 0 && (
                <span className="ml-1 w-4 h-4 rounded-full bg-green-500 text-white text-[10px] flex items-center justify-center">
                  {inProgressAppts}
                </span>
              )}
              {tab.id === 'appointments' && pendingAppts > 0 && (
                <span className="ml-1 w-4 h-4 rounded-full bg-blue-500 text-white text-[10px] flex items-center justify-center">
                  {pendingAppts}
                </span>
              )}
            </button>
          ))}
        </div>
      </header>
 
      <div className="max-w-7xl mx-auto px-4 py-6">
        {isLoading ? (
          <div className="flex items-center justify-center h-64">
            <div className="text-center">
              <div className="animate-spin rounded-full h-10 w-10 border-b-2 border-blue-600 mx-auto mb-3" />
              <p className="text-gray-500 text-sm">Loading dashboard...</p>
            </div>
          </div>
        ) : (
          <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
            {/* ── Main Content ── */}
            <div className="lg:col-span-2 space-y-6">
 
              {/* Live Consultations */}
              {activeTab === 'consultations' && (
                <motion.div initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
                  <Card className="rounded-3xl border-2">
                    <CardHeader>
                      <CardTitle className="flex items-center gap-2">
                        <Video className="w-5 h-5 text-red-500" />
                        Live Video Consultations
                      </CardTitle>
                      <CardDescription>
                        Join appointment-specific consultation rooms
                      </CardDescription>
                    </CardHeader>
                    <CardContent>
                      {activeConsultation ? (
                        <div className="space-y-4">
                          {/* Active call banner */}
                          <div className="rounded-xl border-2 border-green-200 bg-green-50 p-4 flex items-start justify-between gap-4">
                            <div>
                              <p className="font-semibold text-green-900">
                                {activeConsultation.patients?.users?.name || 'Patient'}
                              </p>
                              <p className="text-sm text-green-700">
                                {new Date(activeConsultation.scheduled_at).toLocaleString()}
                              </p>
                              <p className="mt-1 text-sm text-green-800">
                                {activeConsultation.notes || 'General consultation'}
                              </p>
                            </div>
                            <Button
                              size="sm"
                              onClick={endConsultation}
                              className="rounded-xl bg-red-500 hover:bg-red-600 text-white shrink-0"
                            >
                              <PhoneOff className="w-4 h-4 mr-1" />
                              End
                            </Button>
                          </div>
 
                          {/* Video area — padding-bottom trick for 16:9 */}
                          <div className="relative w-full" style={{ paddingBottom: '56.25%' }}>
                            <div className="absolute inset-0">
                              {activeConsultation.livekit_room ? (
                                <React.Suspense fallback={
                                  <div className="h-full bg-gray-900 rounded-xl flex items-center justify-center text-white">
                                    <div className="text-center">
                                      <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-white mx-auto mb-2" />
                                      <p className="text-sm">Loading room...</p>
                                    </div>
                                  </div>
                                }>
                                  <VideoConsultation
                                    roomName={activeConsultation.livekit_room}
                                    participantName={doctorName || user.email || 'Doctor'}
                                    onEnd={endConsultation}
                                  />
                                </React.Suspense>
                              ) : (
                                <div className="h-full bg-gray-900 rounded-xl flex items-center justify-center text-white">
                                  <div className="text-center">
                                    <AlertCircle className="w-10 h-10 mx-auto mb-2 opacity-50" />
                                    <p>Missing video room for this appointment</p>
                                  </div>
                                </div>
                              )}
                            </div>
                          </div>
                        </div>
                      ) : (
                        <div className="space-y-3">
                          {appointments.filter(
                            (a) => a.status === 'scheduled' || a.status === 'in_progress'
                          ).length === 0 ? (
                            <div className="text-center py-12 text-gray-400">
                              <Video className="w-10 h-10 mx-auto mb-3 opacity-40" />
                              <p>No live consultations available</p>
                              <p className="text-sm mt-1">Check back when appointments are scheduled</p>
                            </div>
                          ) : (
                            appointments
                              .filter((a) => a.status === 'scheduled' || a.status === 'in_progress')
                              .map((appointment) => {
                                const canJoin = canJoinAppointment(appointment)
                                return (
                                  <div
                                    key={appointment.id}
                                    className="p-4 border-2 rounded-2xl flex items-center justify-between gap-4 hover:border-blue-200 transition-colors"
                                  >
                                    <div className="min-w-0">
                                      <div className="flex items-center gap-2 flex-wrap">
                                        <h3 className="font-semibold truncate">
                                          {appointment.patients?.users?.name || 'Patient'}
                                        </h3>
                                        <span className={`text-xs px-2 py-0.5 rounded-full font-medium ${STATUS_STYLES[appointment.status]}`}>
                                          {appointment.status.replace('_', ' ')}
                                        </span>
                                      </div>
                                      <p className="text-sm text-gray-500 mt-0.5">
                                        {new Date(appointment.scheduled_at).toLocaleString()}
                                      </p>
                                      {appointment.notes && (
                                        <p className="text-sm text-gray-600 mt-1 truncate">
                                          {appointment.notes}
                                        </p>
                                      )}
                                      {!canJoin && appointment.status === 'scheduled' && (
                                        <p className="text-xs text-amber-600 mt-1 flex items-center gap-1">
                                          <Clock className="w-3 h-3" />
                                          Opens 15 min before appointment
                                        </p>
                                      )}
                                    </div>
                                    <Button
                                      size="sm"
                                      disabled={!canJoin}
                                      onClick={() => joinConsultation(appointment)}
                                      className={`rounded-xl shrink-0 ${canJoin ? 'bg-gradient-to-r from-blue-600 to-purple-600 text-white' : ''}`}
                                    >
                                      <Video className="w-4 h-4 mr-1.5" />
                                      Join
                                    </Button>
                                  </div>
                                )
                              })
                          )}
                        </div>
                      )}
                    </CardContent>
                  </Card>
                </motion.div>
              )}
 
              {/* Appointments */}
              {activeTab === 'appointments' && (
                <motion.div initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
                  <Card className="rounded-3xl border-2">
                    <CardHeader>
                      <CardTitle className="flex items-center gap-2">
                        <Calendar className="w-5 h-5 text-green-500" />
                        All Appointments
                      </CardTitle>
                    </CardHeader>
                    <CardContent>
                      {appointments.length === 0 ? (
                        <div className="text-center py-12 text-gray-400">
                          <Calendar className="w-10 h-10 mx-auto mb-3 opacity-40" />
                          <p>No appointments found</p>
                        </div>
                      ) : (
                        <div className="space-y-3">
                          {appointments.map((appointment) => (
                            <div
                              key={appointment.id}
                              className="p-4 border-2 rounded-2xl hover:border-green-200 transition-colors"
                            >
                              <div className="flex items-start justify-between gap-4">
                                <div className="min-w-0">
                                  <div className="flex items-center gap-2 flex-wrap">
                                    <h3 className="font-semibold">
                                      {appointment.patients?.users?.name || 'Patient'}
                                    </h3>
                                    <span className={`text-xs px-2 py-0.5 rounded-full font-medium ${STATUS_STYLES[appointment.status]}`}>
                                      {appointment.status.replace('_', ' ')}
                                    </span>
                                  </div>
                                  <p className="text-sm text-gray-500 mt-0.5 flex items-center gap-1">
                                    <Clock className="w-3 h-3" />
                                    {new Date(appointment.scheduled_at).toLocaleString()}
                                  </p>
                                  {appointment.notes && (
                                    <p className="text-sm text-gray-600 mt-1">{appointment.notes}</p>
                                  )}
                                  {appointment.patients?.users?.email && (
                                    <p className="text-xs text-gray-400 mt-1">
                                      {appointment.patients.users.email}
                                    </p>
                                  )}
                                </div>
                                {(appointment.status === 'scheduled' || appointment.status === 'in_progress') && (
                                  <Button
                                    size="sm"
                                    variant="outline"
                                    onClick={() => {
                                      joinConsultation(appointment)
                                    }}
                                    disabled={!canJoinAppointment(appointment)}
                                    className="rounded-xl shrink-0"
                                  >
                                    <ChevronRight className="w-4 h-4" />
                                  </Button>
                                )}
                              </div>
                            </div>
                          ))}
                        </div>
                      )}
                    </CardContent>
                  </Card>
                </motion.div>
              )}
 
              {/* Patients */}
              {activeTab === 'patients' && (
                <motion.div initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
                  <Card className="rounded-3xl border-2">
                    <CardHeader>
                      <CardTitle className="flex items-center gap-2">
                        <Users className="w-5 h-5 text-blue-500" />
                        My Patients
                      </CardTitle>
                      <CardDescription>Patients with appointments</CardDescription>
                    </CardHeader>
                    <CardContent>
                      {appointments.length === 0 ? (
                        <div className="text-center py-12 text-gray-400">
                          <Users className="w-10 h-10 mx-auto mb-3 opacity-40" />
                          <p>No patients yet</p>
                        </div>
                      ) : (
                        <div className="space-y-3">
                          {[...new Map(
                            appointments.map((a) => [a.patient_id, a])
                          ).values()].map((apt) => (
                            <div key={apt.patient_id} className="p-4 border-2 rounded-2xl flex items-center justify-between gap-4">
                              <div>
                                <p className="font-semibold">{apt.patients?.users?.name || 'Unknown'}</p>
                                <p className="text-sm text-gray-500">{apt.patients?.users?.email}</p>
                                <p className="text-xs text-gray-400 mt-1">
                                  {appointments.filter((a) => a.patient_id === apt.patient_id).length} appointment(s)
                                </p>
                              </div>
                              <div className="w-9 h-9 rounded-full bg-gradient-to-br from-blue-400 to-purple-500 flex items-center justify-center text-white font-semibold text-sm shrink-0">
                                {(apt.patients?.users?.name || 'P')[0].toUpperCase()}
                              </div>
                            </div>
                          ))}
                        </div>
                      )}
                    </CardContent>
                  </Card>
                </motion.div>
              )}
 
              {/* AI Assistant */}
              {activeTab === 'ai-assistant' && (
                <motion.div initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
                  <Card className="rounded-3xl border-2">
                    <CardHeader>
                      <CardTitle className="flex items-center gap-2">
                        <Brain className="w-5 h-5 text-purple-500" />
                        Live AI Assistant
                      </CardTitle>
                      <CardDescription>Real-time AI suggestions during consultations</CardDescription>
                    </CardHeader>
                    <CardContent className="space-y-4">
                      <div className="flex items-center justify-center p-10 border-2 border-dashed border-gray-300 rounded-2xl">
                        <div className="text-center">
                          <div className={`w-16 h-16 mx-auto mb-4 rounded-full flex items-center justify-center transition-colors ${
                            isListening ? 'bg-red-100 animate-pulse' : 'bg-blue-100'
                          }`}>
                            {isListening ? (
                              <MicOff className="w-8 h-8 text-red-500" />
                            ) : (
                              <Mic className="w-8 h-8 text-blue-500" />
                            )}
                          </div>
                          <p className="text-gray-600 mb-4">
                            {isListening ? 'AI is listening to your consultation...' : 'Start AI-assisted consultation'}
                          </p>
                          <Button
                            onClick={startAIListening}
                            disabled={isListening}
                            className="rounded-2xl bg-gradient-to-r from-blue-600 to-purple-600 text-white"
                          >
                            {isListening ? 'Listening...' : 'Start AI Listening'}
                          </Button>
                        </div>
                      </div>
 
                      {aiSuggestions.length > 0 && (
                        <div className="space-y-2">
                          <h3 className="font-semibold text-gray-800 flex items-center gap-2">
                            <Brain className="w-4 h-4 text-purple-500" />
                            AI Suggestions
                          </h3>
                          {aiSuggestions.map((suggestion, index) => (
                            <motion.div
                              key={index}
                              initial={{ opacity: 0, x: 20 }}
                              animate={{ opacity: 1, x: 0 }}
                              transition={{ delay: index * 0.1 }}
                              className="p-3 bg-blue-50 rounded-2xl border-l-4 border-blue-500"
                            >
                              <p className="text-blue-800 text-sm">{suggestion}</p>
                            </motion.div>
                          ))}
                        </div>
                      )}
                    </CardContent>
                  </Card>
                </motion.div>
              )}
 
              {/* Reports */}
              {activeTab === 'reports' && (
                <motion.div initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
                  <Card className="rounded-3xl border-2">
                    <CardHeader>
                      <CardTitle className="flex items-center gap-2">
                        <FileText className="w-5 h-5 text-orange-500" />
                        Reports
                      </CardTitle>
                    </CardHeader>
                    <CardContent>
                      <div className="text-center py-12 text-gray-400">
                        <FileText className="w-10 h-10 mx-auto mb-3 opacity-40" />
                        <p>Reports coming soon</p>
                      </div>
                    </CardContent>
                  </Card>
                </motion.div>
              )}
            </div>
 
            {/* ── Sidebar ── */}
            <div className="space-y-6">
              {/* Stats */}
              <Card className="rounded-3xl border-2">
                <CardHeader>
                  <CardTitle className="flex items-center gap-2 text-base">
                    <Activity className="w-4 h-4 text-blue-500" />
                    Today's Overview
                  </CardTitle>
                </CardHeader>
                <CardContent className="space-y-3">
                  {[
                    { label: 'Total', value: totalAppts, icon: Calendar, color: 'text-gray-700' },
                    { label: 'In Progress', value: inProgressAppts, icon: Video, color: 'text-green-600' },
                    { label: 'Pending', value: pendingAppts, icon: Clock, color: 'text-blue-600' },
                    { label: 'Completed', value: completedAppts, icon: CheckCircle, color: 'text-gray-500' },
                    {
                      label: 'Cancelled',
                      value: appointments.filter((a) => a.status === 'cancelled').length,
                      icon: XCircle,
                      color: 'text-red-400',
                    },
                  ].map(({ label, value, icon: Icon, color }) => (
                    <div key={label} className="flex items-center justify-between">
                      <span className="flex items-center gap-2 text-gray-600 text-sm">
                        <Icon className={`w-4 h-4 ${color}`} />
                        {label}
                      </span>
                      <span className={`font-bold ${color}`}>{value}</span>
                    </div>
                  ))}
                </CardContent>
              </Card>
 
              {/* AI Insights */}
              <Card className="rounded-3xl border-2">
                <CardHeader>
                  <CardTitle className="flex items-center gap-2 text-base">
                    <TrendingUp className="w-4 h-4 text-purple-500" />
                    AI Insights
                  </CardTitle>
                </CardHeader>
                <CardContent className="space-y-3">
                  {[
                    { text: 'Patient compliance improved 23% this month', color: 'blue' },
                    { text: 'Early diagnosis accuracy: 94%', color: 'green' },
                    { text: '3 medication interactions prevented', color: 'purple' },
                  ].map(({ text, color }) => (
                    <div key={text} className={`p-3 bg-${color}-50 rounded-2xl border border-${color}-200`}>
                      <p className={`text-${color}-800 text-sm`}>{text}</p>
                    </div>
                  ))}
                </CardContent>
              </Card>
 
              {/* Next appointment */}
              {appointments.find((a) => a.status === 'scheduled') && (
                <Card className="rounded-3xl border-2 border-blue-200 bg-blue-50">
                  <CardHeader className="pb-2">
                    <CardTitle className="text-sm text-blue-800 flex items-center gap-2">
                      <Clock className="w-4 h-4" />
                      Next Appointment
                    </CardTitle>
                  </CardHeader>
                  <CardContent>
                    {(() => {
                      const next = appointments.find((a) => a.status === 'scheduled')!
                      return (
                        <div>
                          <p className="font-semibold text-blue-900">
                            {next.patients?.users?.name || 'Patient'}
                          </p>
                          <p className="text-sm text-blue-700 mt-0.5">
                            {new Date(next.scheduled_at).toLocaleString()}
                          </p>
                          {next.notes && (
                            <p className="text-xs text-blue-600 mt-1">{next.notes}</p>
                          )}
                        </div>
                      )
                    })()}
                  </CardContent>
                </Card>
              )}
            </div>
          </div>
        )}
      </div>
    </div>
  )
}