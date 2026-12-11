import "@typespec/http";

using Http;

namespace PolitoAPI;

// Exams list example
const _ex_getExams_resp = #{
  returnType: #{
    statusCode: 200,
    body: #{
      data: #[
        #{
          id: 888137,
          course: #{
            id: 262147,
            shortcode: "01UDROV",
            name: "Cybersecurity (AA-ZZ)",
            teacher: #{ id: 1847, name: "Antonio Lioy" },
            surnameRange: "AA-ZZ",
            courseInstanceId: 0,
            moduleNumber: 1,
          },
          type: "Scritto",
          status: "booked",
          bookingStartsAt: null,
          bookingEndsAt: utcDateTime.fromISO("2022-08-23T14:00:00Z"),
          examStartsAt: utcDateTime.fromISO("2022-08-29T08:00:00Z"),
          examEndsAt: utcDateTime.fromISO("2022-08-29T10:00:00Z"),
          bookedCount: 12,
          availableCount: 8,
          notes: null,
          places: #[],
          isReschedulable: false,
          question: null,
          feedback: "Esiste già una prenotazione per l'esame in questione",
          requestReason: null,
          requestDetails: null,
        },
        #{
          id: 887981,
          course: #{
            id: 262789,
            shortcode: "01NYHOV",
            name: "System and device programming (AA-ZZ)",
            teacher: #{ id: 2893, name: "Stefano Quer" },
            surnameRange: "AA-ZZ",
            courseInstanceId: 0,
            moduleNumber: 1,
          },
          type: "Esami scritti a risposta aperta o chiusa tramite PC",
          status: "available",
          bookingStartsAt: null,
          bookingEndsAt: utcDateTime.fromISO("2022-09-02T14:00:00Z"),
          examStartsAt: utcDateTime.fromISO("2022-09-08T14:00:00Z"),
          examEndsAt: utcDateTime.fromISO("2022-09-08T18:00:00Z"),
          bookedCount: 42,
          availableCount: 108,
          notes: null,
          places: #[],
          isReschedulable: false,
          question: null,
          feedback: null,
          requestReason: null,
          requestDetails: null,
        }
      ],
    },
  },
};
