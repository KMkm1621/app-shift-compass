import { createServerFn } from "@tanstack/react-start";
import { z } from "zod";
import { requireSupabaseAuth } from "@/integrations/supabase/auth-middleware";

export const erklaereZuschlaege = createServerFn({ method: "POST" })
  .middleware([requireSupabaseAuth])
  .inputValidator((d) => z.object({ text: z.string().min(1).max(6000) }).parse(d))
  .handler(async ({ data }) => {
    const { generateResponse, GatewayError } = await import("@lovable.dev/ai-gateway");
    try {
      const res = await generateResponse({
        model: "openai/gpt-6-astra",
        instructions:
          "Du erklärst Mitarbeitern einer deutschen Druckerei in einfacher Sprache, welche Teile ihrer Schichtzuschläge nach § 3b EStG typischerweise steuerfrei und welche steuerpflichtig sein können (Nacht 20–6 Uhr 25 %, 0–4 Uhr 40 % bei Beginn vor 0 Uhr, Sonntag 50 %, Feiertag 125 %, 24.12. ab 14 Uhr, 25./26.12. und 1.5. 150 %, Grundlohn max. 50 €/h). Nutze nur die übergebenen Zahlen, erfinde nichts. Rechne nachvollziehbar vor. Sozialversicherung kurz erwähnen (Grenze 25 €/h). Schließe immer mit dem Hinweis, dass dies eine Schätzung ist und nur die Lohnabrechnung bzw. der Steuerberater verbindlich ist. Keine Tabellen, kurze Absätze, max. 250 Wörter.",
        input: data.text,
      });
      const text = res.output
        .flatMap((o) => (o.type === "message" ? o.content : []))
        .map((c) => (c.type === "output_text" ? c.text : ""))
        .join("");
      return { text, error: null as string | null };
    } catch (e) {
      console.error("KI-Erklärung fehlgeschlagen", e);
      const msg = e instanceof GatewayError && e.httpStatus === 402
        ? "Das KI-Guthaben ist aufgebraucht."
        : "Die Erklärung konnte gerade nicht erstellt werden. Bitte später erneut versuchen.";
      return { text: "", error: msg };
    }
  });
