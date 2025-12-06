package ldh.sinhvien.webqlrr.Helpers;

import java.time.LocalDate;
import java.util.concurrent.atomic.AtomicInteger;

public class CodeGenerator {
    private static final AtomicInteger SEQ = new AtomicInteger(1);
    public static String nextIncidentCode() {
        String ymd = LocalDate.now().toString().replaceAll("-", ""); // 20251004
        int n = SEQ.getAndIncrement();
        return "SC-" + ymd + "-" + String.format("%03d", n);
    }
}

