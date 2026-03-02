import java.util.ArrayList;
import java.util.List;
import java.util.Arrays;
import java.util.HashMap;
import java.util.Map;

public class Anagrams {
	public static void main(String[] args) {
		System.out.println();
	}
	
	
    public List<List<String>> groupAnagrams(String[] strs) {
    	List<List<String>> retVal = new ArrayList<List<String>>();
    	Map<String, List<String>> mapList = new HashMap<String, List<String>>();
    	for( String s : strs)
    	{
    		char [] c = s.toCharArray();
    		Arrays.sort(c);
    		
    		mapList.putIfAbsent(c.toString(), new ArrayList<String>());
    		mapList.get(c.toString()).add(s);
    		
    	}
    	
    	retVal = new ArrayList<List<String>>(mapList.values());
    	return retVal;        
    }
    
    class MyStack {

        ArrayList<Integer> cars;
        /** Initialize your data structure here. */
        public MyStack() {
            this.cars = new ArrayList<Integer>();
        }
        
        /** Push element x onto stack. */
        public void push(int x) {
            this.cars.add(x);
        }
        
        /** Removes the element on top of the stack and returns that element. */
        public int pop() {
        	int retCal = 0;
            if(this.cars.size()> 0)
            {
            	retCal = this.cars.get(this.cars.size());
            	this.cars.remove(this.cars.size());
            }
            return retCal;
        }
        
        /** Get the top element. */
        public int top() {
        	int retCal = 0;
            if(this.cars.size()> 0)
            {
            	retCal = this.cars.get(this.cars.size());
            }
            return retCal;
        }
        
        /** Returns whether the stack is empty. */
        public boolean empty() {
            if(this.cars.size()> 0)
            {
            	return false;
            }
            else
            {
            	return true;
            }
        }
    }

    /**
     * Your MyStack object will be instantiated and called as such:
     * MyStack obj = new MyStack();
     * obj.push(x);
     * int param_2 = obj.pop();
     * int param_3 = obj.top();
     * boolean param_4 = obj.empty();
     */
}
