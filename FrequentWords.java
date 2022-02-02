import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class FrequentWords {

	public static void main(String[] args) {
		String [] words = {"i","love","leetcode","i","love","coding"};
		int k = 2;
		System.out.println(topKFrequent(words, k));
	}
	
    public static List<String> topKFrequent(String[] words, int k) {
    	Map<String, Integer> mapList = new HashMap<String, Integer>();
    	for(String s : words)
    	{
    		if(mapList.containsKey(s))
    		{			
    			mapList.put(s, mapList.get(s)+ 1);
    		}
    		else
    		{
        		mapList.putIfAbsent(s, 1);
    		}
    	}
    	System.out.println(mapList);
    	
    	return sortByValue(mapList, k);
    	
    }
    public static List<String> sortByValue(Map<String, Integer> hm, int k)
    { 	
    	List<String> retVal = new ArrayList<String>();
    	
		while(!hm.isEmpty() && k > 0 )
		{
			int currInt = 0;
			String currString = "";
			for (Map.Entry<String,Integer> entry : hm.entrySet())
			{
				if(entry.getValue() > currInt)
				{
					currInt = entry.getValue();
					currString = entry.getKey();
				}
				else if (entry.getValue() == currInt)
				{
					if(entry.getKey().compareTo(currString) > 0)
					{
						currInt = entry.getValue();
						currString = entry.getKey();
					}
					
				}
			}
			hm.remove(currString);
			retVal.add(currString);
			k--;					
		}

        return retVal;
    }

}
