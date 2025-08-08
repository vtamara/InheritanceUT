Source code of contract InheritanceUT published at
https://sepolia.basescan.org/address/0xF90dA05e77a33Fe6D64bc2Df84e7dd0069A2111C#code


Downloaded with:

```sh
npx savecontract --address 0xF90dA05e77a33Fe6D64bc2Df84e7dd0069A2111C --chainid 84532 -k MY_ETHERSCAN_API_KEY
```

Trying to compile with Remix 0.69.0 presents compilation problems.

Line 148 of `Cafe.sol`: 
```
TypeError: Function has override specified but does not override anything. 
```

Lines 234 to 241 of `InheritanceUT.sol`:  
```
TypeError: No arguments passed to the base constructor. Specify the arguments or mark "InheritanceUT" as abstract.
   --> InheritanceUT/contracts/InheritanceUT.sol:234:1:
    |
234 | contract InheritanceUT is Cafe {
    | ^ (Relevant source part starts here and spans across multiple lines).
Note: Base constructor parameters:
  --> @openzeppelin/contracts/access/Ownable.sol:38:16:
   |
38 |     constructor(address initialOwner) {
```
