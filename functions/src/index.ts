import * as admin from "firebase-admin";
import { onSchedule } from "firebase-functions/v2/scheduler";
import { onRequest } from "firebase-functions/v2/https";

admin.initializeApp();

const db = admin.firestore();

export const reminderSweep = onSchedule("every 60 minutes", async () => {
  const usersSnapshot = await db.collection("users").get();

  for (const userDoc of usersSnapshot.docs) {
    const userId = userDoc.id;
    const assignments = await db
      .collection("users")
      .doc(userId)
      .collection("assignments")
      .where("status", "==", "pending")
      .get();

    console.log(`Checked ${assignments.size} assignments for user ${userId}`);
  }
});

export const apiHealth = onRequest(async (_req, res) => {
  res.status(200).json({
    ok: true,
    service: "student-study-planner-functions"
  });
});
