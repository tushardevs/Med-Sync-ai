import { useState, useEffect } from 'react'
import { Calendar, Clock, User, Video, Check } from 'lucide-react'
import { Button } from './button'
import { Card } from './card'
import { Input } from './input'
import { Textarea } from './textarea'
import { AppointmentService } from '../../lib/appointments'

interface BookAppointmentProps {
  patientId: string
  onBooked?: () => void
  onCancel?: () => void
}

interface Doctor {
  id: string
  user_id: string
  specialty: string
  users: {
    name: string
    email: string
  }
}

export function BookAppointment({ patientId, onBooked, onCancel }: BookAppointmentProps) {
  const [doctors, setDoctors] = useState<Doctor[]>([])
  const [selectedDoctor, setSelectedDoctor] = useState<string>('')
  const [selectedDate, setSelectedDate] = useState('')
  const [selectedTime, setSelectedTime] = useState('')
  const [duration, setDuration] = useState(30)
  const [notes, setNotes] = useState('')
  const [isLoading, setIsLoading] = useState(false)
  const [isBooking, setIsBooking] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [success, setSuccess] = useState(false)

  useEffect(() => {
    loadDoctors()
  }, [])

  const loadDoctors = async () => {
    setIsLoading(true)
    try {
      const data = await AppointmentService.getAvailableDoctors()
      setDoctors(data)
    } catch (error) {
      console.error('Error loading doctors:', error)
      setError('Failed to load doctors')
    } finally {
      setIsLoading(false)
    }
  }

  const handleBook = async () => {
    if (!selectedDoctor || !selectedDate || !selectedTime) {
      setError('Please fill in all required fields')
      return
    }

    setIsBooking(true)
    setError(null)

    try {
      const scheduledAt = new Date(`${selectedDate}T${selectedTime}`).toISOString()

      await AppointmentService.createAppointment({
        patient_id: patientId,
        doctor_id: selectedDoctor,
        scheduled_at: scheduledAt,
        duration_minutes: duration,
        status: 'scheduled',
        notes: notes || undefined
      })

      setSuccess(true)
      setTimeout(() => {
        if (onBooked) onBooked()
      }, 2000)
    } catch (error) {
      console.error('Error booking appointment:', error)
      setError('Failed to book appointment. Please try again.')
    } finally {
      setIsBooking(false)
    }
  }

  const timeSlots = [
    '09:00', '09:30', '10:00', '10:30', '11:00', '11:30',
    '12:00', '12:30', '14:00', '14:30', '15:00', '15:30',
    '16:00', '16:30', '17:00', '17:30'
  ]

  if (success) {
    return (
      <Card className="p-8 max-w-md mx-auto">
        <div className="text-center">
          <div className="w-16 h-16 bg-green-100 rounded-full flex items-center justify-center mx-auto mb-4">
            <Check className="w-8 h-8 text-green-600" />
          </div>
          <h3 className="text-xl font-semibold mb-2">Appointment Booked!</h3>
          <p className="text-gray-600 mb-4">
            Your video consultation has been scheduled successfully.
          </p>
          <p className="text-sm text-gray-500">
            You will receive a confirmation email with the LiveKit room details.
          </p>
        </div>
      </Card>
    )
  }

  return (
    <Card className="p-6 max-w-2xl mx-auto">
      <div className="flex items-center justify-between mb-6">
        <h2 className="text-2xl font-bold flex items-center gap-2">
          <Calendar className="w-6 h-6 text-blue-600" />
          Book Appointment
        </h2>
        {onCancel && (
          <Button variant="ghost" onClick={onCancel}>
            Cancel
          </Button>
        )}
      </div>

      {error && (
        <div className="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded-lg mb-4">
          {error}
        </div>
      )}

      {isLoading ? (
        <div className="text-center py-8">
          <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600 mx-auto"></div>
          <p className="mt-2 text-gray-600">Loading available doctors...</p>
        </div>
      ) : (
        <div className="space-y-6">
          {/* Select Doctor */}
          <div>
            <label className="block text-sm font-medium mb-2 flex items-center gap-2">
              <User className="w-4 h-4" />
              Select Doctor
            </label>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
              {doctors.map((doctor) => (
                <button
                  key={doctor.user_id}
                  onClick={() => setSelectedDoctor(doctor.user_id)}
                  className={`p-4 border-2 rounded-lg text-left transition ${
                    selectedDoctor === doctor.user_id
                      ? 'border-blue-500 bg-blue-50'
                      : 'border-gray-200 hover:border-gray-300'
                  }`}
                >
                  <div className="font-semibold">{doctor.users?.name || 'Unknown Doctor'}</div>
                  <div className="text-sm text-gray-600">{doctor.specialty}</div>
                </button>
              ))}
            </div>
            {doctors.length === 0 && (
              <p className="text-gray-500 text-sm">No verified doctors available</p>
            )}
          </div>

          {/* Select Date */}
          <div>
            <label className="block text-sm font-medium mb-2 flex items-center gap-2">
              <Calendar className="w-4 h-4" />
              Select Date
            </label>
            <Input
              type="date"
              value={selectedDate}
              onChange={(e) => setSelectedDate(e.target.value)}
              min={new Date().toISOString().split('T')[0]}
              className="w-full"
            />
          </div>

          {/* Select Time */}
          <div>
            <label className="block text-sm font-medium mb-2 flex items-center gap-2">
              <Clock className="w-4 h-4" />
              Select Time
            </label>
            <div className="grid grid-cols-4 md:grid-cols-8 gap-2">
              {timeSlots.map((time) => (
                <button
                  key={time}
                  onClick={() => setSelectedTime(time)}
                  className={`py-2 px-3 border-2 rounded-lg text-sm transition ${
                    selectedTime === time
                      ? 'border-blue-500 bg-blue-50 text-blue-700'
                      : 'border-gray-200 hover:border-gray-300'
                  }`}
                >
                  {time}
                </button>
              ))}
            </div>
          </div>

          {/* Duration */}
          <div>
            <label className="block text-sm font-medium mb-2 flex items-center gap-2">
              <Clock className="w-4 h-4" />
              Duration (minutes)
            </label>
            <div className="flex gap-2">
              {[15, 30, 45, 60].map((mins) => (
                <button
                  key={mins}
                  onClick={() => setDuration(mins)}
                  className={`py-2 px-4 border-2 rounded-lg transition ${
                    duration === mins
                      ? 'border-blue-500 bg-blue-50 text-blue-700'
                      : 'border-gray-200 hover:border-gray-300'
                  }`}
                >
                  {mins} min
                </button>
              ))}
            </div>
          </div>

          {/* Notes */}
          <div>
            <label className="block text-sm font-medium mb-2">
              Notes (optional)
            </label>
            <Textarea
              placeholder="Describe your symptoms or reason for visit..."
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
              rows={3}
            />
          </div>

          {/* Video Consultation Info */}
          <div className="bg-blue-50 border border-blue-200 rounded-lg p-4">
            <div className="flex items-start gap-3">
              <Video className="w-5 h-5 text-blue-600 mt-0.5" />
              <div>
                <p className="font-medium text-blue-900">Video Consultation</p>
                <p className="text-sm text-blue-700">
                  This appointment will include a video consultation via LiveKit with AI-powered translation support.
                </p>
              </div>
            </div>
          </div>

          {/* Submit Button */}
          <Button
            onClick={handleBook}
            disabled={isBooking || !selectedDoctor || !selectedDate || !selectedTime}
            className="w-full"
            size="lg"
          >
            {isBooking ? 'Booking...' : 'Book Appointment'}
          </Button>
        </div>
      )}
    </Card>
  )
}
