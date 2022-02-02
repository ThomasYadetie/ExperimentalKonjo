import java.util.ArrayList;
import java.util.List;

public class ReverseInteger {
    public static void main(String[] args) {
        System.out.println(reverse(-2147483412));
    }
    public static int reverse(int x) {
        //Stack<Integer> revData = new Stack<>();
        List<Integer> revData = new ArrayList<>();
        int max = Integer.MAX_VALUE/2;
        int min = Integer.MIN_VALUE;
        boolean negative = false;
        if(x<min || x> max) {
            return 0;
        }
        if(x<0) {
            negative = true;
            x = x* -1;
        }
        int factor = 1;
        if(x<10 ) {
            if(negative) {
                return x*-1;
            }
            return x;
        }
        while(x != 0) {
            revData.add( x%10);
            x= x/10;
            factor = factor*10;
        }
        factor = factor/10;
        int retVal = 0;
        for(int i = 0; i<revData.size(); i++) {
            
            int temp = revData.get(i) * factor;
            retVal = retVal + temp;
            factor = factor/10;
        }
        if(negative) {
            return retVal*-1;
        }
        return retVal;
    }
}
