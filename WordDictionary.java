import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
public class WordDictionary {
    public static void main(String[] args) {
        Dictionary w = new Dictionary();
        //[[],["bad"],["dad"],["mad"],["pad"],["bad"],[".ad"],["b.."]]
        w.addWord("bad");
        w.addWord("dad");
        w.addWord("mad");


        System.out.println(w.search("pad"));
        System.out.println(w.search("bad"));
        System.out.println(w.search(".ad"));
        System.out.println(w.search("b.."));

    }
}
class Dictionary {

    private Map<String, String> d;
    private Map<Integer, List<String>> dSize;
    public Dictionary() {
        d = new HashMap<>();
        dSize = new HashMap<>();
    }
    
    public void addWord(String word) {
        d.put(word, word);
        if(dSize.containsKey(word.length())) {
            dSize.get(word.length()).add(word);
        } else {
            List<String> a = new ArrayList<>();
            a.add(word);
            dSize.put(word.length(), a);
        }
    }
    
    public boolean search(String word) {
        if(d.get(word) != null) {
            return true;
        }
        else {
            char [] charWord = word.toCharArray();
            for(int i = 0; i <charWord.length; i++)
            {
                if(charWord[i] == '.') {
                    return searchPridiction(charWord);
                }
            }
            word.toCharArray();
        }
        return false;
    }

    private boolean searchPridiction(char[] c ) {
        if(dSize.containsKey(c.length)) {
            for (String data : dSize.get(c.length)) {
                char[] currChar = data.toCharArray();
                int counter =0;
                for(int i = 0; i<c.length; i++)
                {
                    if(c[i] != '.'){
                        if(c[i] == currChar[i]){
                            counter++;
                        } else {
                            i = c.length;
                        }
                    }else{
                        counter++;
                    }
                } 
                if(counter == c.length) {
                    return true;
                }
            }
        }
        return false;
    } 
}
