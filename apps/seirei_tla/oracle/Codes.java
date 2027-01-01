import java.lang.reflect.Field;
import java.lang.reflect.Modifier;
import tla2sany.semantic.ErrorCode;
import tlc2.output.EC;

/** Prints the message codes of TLC with their exit statuses, its named exit statuses, and the codes of its parser. */
public class Codes {
    public static void main(final String[] args) throws IllegalAccessException {
        for (final Field field : EC.class.getDeclaredFields()) {
            if (field.getType() == int.class) {
                final int code = field.getInt(null);
                System.out.println("code\t" + code + "\t" + field.getName() + "\t" + EC.ExitStatus.errorConstantToExitStatus(code));
            }
        }
        for (final Field field : EC.ExitStatus.class.getDeclaredFields()) {
            if (field.getType() == int.class && Modifier.isPublic(field.getModifiers())) {
                System.out.println("status\t" + field.getInt(null) + "\t" + field.getName());
            }
        }
        for (final ErrorCode code : ErrorCode.values()) {
            System.out.println("parser\t" + code.getStandardValue() + "\t" + code + "\t" + code.getSeverityLevel());
        }
    }
}
