import java.util.HashMap;
import java.util.Map;

public class longestString {
public static void main(String[] args) {
    System.out.println(lengthOfLongestSubstring("abcabcbb"));
}

    public static int lengthOfLongestSubstring(String s) {
        Map<Character, Integer> m = new HashMap<>();
        char[] a = s.toCharArray();
        int num = 0;
        for(int i = 0; i < a.length; i++) {
            num++;
            if(!m.containsKey(a[i])) {
                m.put(a[i], 1);
                
            } else {
                num = 0;
                m.clear();
            }
        }
        return m.size();
    }

}
