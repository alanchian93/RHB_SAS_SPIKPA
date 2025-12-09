/* ----------------------------------------
Code exported from SAS Enterprise Guide
DATE: Tuesday, 9 December, 2025     TIME: 10:38:30 AM
PROJECT: ReconRpt_AlanDesktop
PROJECT PATH: D:\ReconRpt_AlanDesktop.egp
---------------------------------------- */

/* Unable to determine code to assign library SF on Local */
/* Unable to determine code to assign library SF_ARCH on Local */

/* ---------------------------------- */
/* MACRO: enterpriseguide             */
/* PURPOSE: define a macro variable   */
/*   that contains the file system    */
/*   path of the WORK library on the  */
/*   server.  Note that different     */
/*   logic is needed depending on the */
/*   server type.                     */
/* ---------------------------------- */
%macro enterpriseguide;
%global sasworklocation;
%local tempdsn unique_dsn path;

%if &sysscp=OS %then %do; /* MVS Server */
	%if %sysfunc(getoption(filesystem))=MVS %then %do;
        /* By default, physical file name will be considered a classic MVS data set. */
	    /* Construct dsn that will be unique for each concurrent session under a particular account: */
		filename egtemp '&egtemp' disp=(new,delete); /* create a temporary data set */
 		%let tempdsn=%sysfunc(pathname(egtemp)); /* get dsn */
		filename egtemp clear; /* get rid of data set - we only wanted its name */
		%let unique_dsn=".EGTEMP.%substr(&tempdsn, 1, 16).PDSE"; 
		filename egtmpdir &unique_dsn
			disp=(new,delete,delete) space=(cyl,(5,5,50))
			dsorg=po dsntype=library recfm=vb
			lrecl=8000 blksize=8004 ;
		options fileext=ignore ;
	%end; 
 	%else %do; 
        /* 
		By default, physical file name will be considered an HFS 
		(hierarchical file system) file. 
		*/
		%if "%sysfunc(getoption(filetempdir))"="" %then %do;
			filename egtmpdir '/tmp';
		%end;
		%else %do;
			filename egtmpdir "%sysfunc(getoption(filetempdir))";
		%end;
	%end; 
	%let path=%sysfunc(pathname(egtmpdir));
    %let sasworklocation=%sysfunc(quote(&path));  
%end; /* MVS Server */
%else %do;
	%let sasworklocation = "%sysfunc(getoption(work))/";
%end;
%if &sysscp=VMS_AXP %then %do; /* Alpha VMS server */
	%let sasworklocation = "%sysfunc(getoption(work))";                         
%end;
%if &sysscp=CMS %then %do; 
	%let path = %sysfunc(getoption(work));                         
	%let sasworklocation = "%substr(&path, %index(&path,%str( )))";
%end;
%mend enterpriseguide;

%enterpriseguide


/* Conditionally delete set of tables or views, if they exists          */
/* If the member does not exist, then no action is performed   */
%macro _eg_conditional_dropds /parmbuff;
	
   	%local num;
   	%local stepneeded;
   	%local stepstarted;
   	%local dsname;
	%local name;

   	%let num=1;
	/* flags to determine whether a PROC SQL step is needed */
	/* or even started yet                                  */
	%let stepneeded=0;
	%let stepstarted=0;
   	%let dsname= %qscan(&syspbuff,&num,',()');
	%do %while(&dsname ne);	
		%let name = %sysfunc(left(&dsname));
		%if %qsysfunc(exist(&name)) %then %do;
			%let stepneeded=1;
			%if (&stepstarted eq 0) %then %do;
				proc sql;
				%let stepstarted=1;

			%end;
				drop table &name;
		%end;

		%if %sysfunc(exist(&name,view)) %then %do;
			%let stepneeded=1;
			%if (&stepstarted eq 0) %then %do;
				proc sql;
				%let stepstarted=1;
			%end;
				drop view &name;
		%end;
		%let num=%eval(&num+1);
      	%let dsname=%qscan(&syspbuff,&num,',()');
	%end;
	%if &stepstarted %then %do;
		quit;
	%end;
%mend _eg_conditional_dropds;


/* save the current settings of XPIXELS and YPIXELS */
/* so that they can be restored later               */
%macro _sas_pushchartsize(new_xsize, new_ysize);
	%global _savedxpixels _savedypixels;
	options nonotes;
	proc sql noprint;
	select setting into :_savedxpixels
	from sashelp.vgopt
	where optname eq "XPIXELS";
	select setting into :_savedypixels
	from sashelp.vgopt
	where optname eq "YPIXELS";
	quit;
	options notes;
	GOPTIONS XPIXELS=&new_xsize YPIXELS=&new_ysize;
%mend _sas_pushchartsize;

/* restore the previous values for XPIXELS and YPIXELS */
%macro _sas_popchartsize;
	%if %symexist(_savedxpixels) %then %do;
		GOPTIONS XPIXELS=&_savedxpixels YPIXELS=&_savedypixels;
		%symdel _savedxpixels / nowarn;
		%symdel _savedypixels / nowarn;
	%end;
%mend _sas_popchartsize;


ODS PROCTITLE;
OPTIONS DEV=SVG;
GOPTIONS XPIXELS=0 YPIXELS=0;
%macro HTML5AccessibleGraphSupported;
    %if %_SAS_VERCOMP_FV(9,4,4, 0,0,0) >= 0 %then ACCESSIBLE_GRAPH;
%mend;
FILENAME EGHTMLX TEMP;
ODS HTML5(ID=EGHTMLX) FILE=EGHTMLX
    OPTIONS(BITMAP_MODE='INLINE')
    %HTML5AccessibleGraphSupported
    ENCODING='utf-8'
    STYLE=HTMLBlue
    NOGTITLE
    NOGFOOTNOTE
    GPATH=&sasworklocation
;

/*   START OF NODE: Initial_Table_Creation   */
%LET _CLIENTTASKLABEL='Initial_Table_Creation';
%LET _CLIENTPROCESSFLOWNAME='[Daily]-Spikpa';
%LET _CLIENTPROJECTPATH='D:\ReconRpt_AlanDesktop.egp';
%LET _CLIENTPROJECTPATHHOST='MYRHB-453228ICN';
%LET _CLIENTPROJECTNAME='ReconRpt_AlanDesktop.egp';
%LET _SASPROGRAMFILE='';
%LET _SASPROGRAMFILEHOST='';

/* Startup GIS connection */
%include "\\10.188.1.93\ins1\INS2-IT-Dev\Integration_COE\6.Intergration_Recon_Report\SAS_Related\sas_connection.txt";

%let current_date = %sysfunc(date(), yymmddn8.); /* Define the current date stamp in the desired format */
%symdel nowTS printLog / nowarn;
%macro nowTS;
  %sysfunc(putn(%sysfunc(datetime()), datetime23.4))
  quit; /* <-- allows SAS EG to finalize macro compilation before first call */
%mend nowTS;

%macro printLog(seq,label);
  %put NOTE: [&seq.]-(%nowTS)-&label.;
  quit; /* <-- allows SAS EG to finalize macro compilation before first call */
%mend printLog;

%printLog(01,[INFO]: SAS_PROGRAM (Initial_Table_Creation) - START - Build function);
%macro backup_MAST_PROB_SPIKPA;

/* ================================================================
	@@ Author: AlanChian 
	@@ Created: 28-Oct-2025
	@@ Function Desc: This function to backup the existing data from [SAS_SPIKPA_MAST_PROB] to avoid table/data missing during the process.
	@@ Enhancement:
		* [Date]-[Author]-[Description]
   ================================================================= */
	%printLog(02,[INFO]: macro(backup_MAST_PROB_SPIKPA) - START);

    /* Check if the table exists in SF library */
    %if %sysfunc(exist(SF.SAS_SPIKPA_MAST_PROB)) %then %do;
        %printLog(02,[INFO]: macro(backup_MAST_PROB_SPIKPA) - [tbl_SAS_SPIKPA_MAST_PROB] exists in SF library. Ready for back-up);
		proc sql noprint;
			CREATE TABLE SF_ARCH.SAS_SPIKPA_MAST_PROB_&current_date as SELECT * FROM SF.SAS_SPIKPA_MAST_PROB;
		quit;
    %end;
    %else %do;
		%printLog(02,[INFO]: macro(backup_MAST_PROB_SPIKPA) - [tbl_SAS_SPIKPA_MAST_PROB] does not exist. Skipp for the table backup process;
    %end;

	%printLog(02,[INFO]: macro(backup_MAST_PROB_SPIKPA) - END);
%mend backup_MAST_PROB_SPIKPA;

%macro tbl_SAS_SPIKPA_MAST_PROB;
/*REMARK!: Only create during first time setup / if [SAS_SPIKPA_MAST_PROB] not exists in sharedfolder path.*/
/* ================================================================
	@@ Author: AlanChian 
	@@ Created: 17-Oct-2025
	@@ Function Desc: This function to create a new table [SAS_SPIKPA_MAST_PROB] to store all problematic SPIKPA transaction for further monitoring.
	@@ Enhancement:
		* [Date]-[Author]-[Description]
   ================================================================= */
	%printLog(03,[INFO]: macro(tbl_SAS_SPIKPA_MAST_PROB) - START);

    /* Check if the table exists in SF library */
    %if %sysfunc(exist(SF.SAS_SPIKPA_MAST_PROB)) %then %do;
        %printLog(03,[INFO]: macro(tbl_SAS_SPIKPA_MAST_PROB) - [tbl_SAS_SPIKPA_MAST_PROB] already exists in SF library. Skipping creation.);
    %end;
    %else %do;
        %printLog(03,[INFO]: macro(tbl_SAS_SPIKPA_MAST_PROB) - [tbl_SAS_SPIKPA_MAST_PROB] does not exist. Creating new table.);

        proc sql;
            create table SF.SAS_SPIKPA_MAST_PROB
            (
                VCH_BATCH_NO               char(40)  label='Batch Number',
                VCH_COVER_NOTE             char(60)  label='Cover Note Number',
                VCH_DIAMOND_SENT_TO_SPIKPA char(1)   label='Diamond Sent to SPIKPA Indicator',
                VCH_SPIKPA_REPLY_IND       char(1)   label='SPIKPA Replied Indicator',
                DTT_RHBI_TRN_CREATED       datetime  format=datetime20. label='DateTime RHBI FW Created Date',
                DTT_SPIKPA_EMAIL_RECEIVED  datetime  format=datetime20. label='DateTime Email Sent To SPIKPA',
                DTT_SPIKPA_PROCESS_DT      datetime  format=datetime20. label='DateTime SPIKPA Processed',
                DTT_SPIKPA_ACKN_DT         datetime  format=datetime20. label='DateTime SPIKPA Acknowledged',
                DTT_RHBI_EMAIL_RECEIVED    datetime  format=datetime20. label='DateTime RHBI Received Email',
                VCH_STATUS                 char(20)  label='Matching Result Status',
                VCH_SUBJECT                char(200) label='SPIKPA Email Subject',
                VCH_REMARK                 char(500) label='Remark',
                DTT_SAS_CREATED_DT         datetime  format=datetime20. label='SAS Record Creation DateTime',
                DTT_SAS_UPD_DT             datetime  format=datetime20. label='SAS Record Update DateTime'
            );
        quit;

        /* Add indexes for reporting & join performance */
        proc datasets lib=SF nolist;
            modify SAS_SPIKPA_MAST_PROB;
            index create VCH_BATCH_NO;
            index create VCH_COVER_NOTE;
        quit;
    %end;

	%put NOTE: (%nowTS)-&ITC_logStatB. - END;
	%printLog(03,[INFO]: macro(tbl_SAS_SPIKPA_MAST_PROB) - END);
%mend tbl_SAS_SPIKPA_MAST_PROB;


%macro tbl_SAS_SPIKPA_ALL_DATA;

/* ================================================================
	@@ Author: AlanChian 
	@@ Created: 17-Oct-2025
	@@ Function Desc: This function to create a new table [SAS_SPIKPA_ALL_DATA] to Final joined/matched status between REQ and RESP tables
	@@ Enhancement:
		* [Date]-[Author]-[Description]
   ================================================================= */
	%printLog(03,[INFO]: macro(tbl_SAS_SPIKPA_ALL_DATA) - START);
	%printLog(03,[INFO]: macro(tbl_SAS_SPIKPA_ALL_DATA) - Create a new table [SAS_SPIKPA_ALL_DATA] to Final joined/matched status between REQ and RESP tables);
	
	proc sql;
	   drop table SF.SAS_SPIKPA_ALL_DATA;
	   create table SF.SAS_SPIKPA_ALL_DATA
	   (
	       VCH_BATCH_NO               char(40)  label='Batch Number',
		   VCH_COVER_NOTE             char(60)  label='Cover Note Number',
		   VCH_DIAMOND_SENT_TO_SPIKPA char(1)   label='Diamond Sent to SPIKPA Indicator',
	       VCH_SPIKPA_REPLY_IND       char(1)   label='SPIKPA Replied Indicator',
	       DTT_RHBI_TRN_CREATED       datetime  format=datetime20. label='DateTime RHBI FW Created Date',
	       DTT_SPIKPA_EMAIL_RECEIVED  datetime  format=datetime20. label='DateTime Email Sent To SPIKPA',
	       DTT_SPIKPA_PROCESS_DT      datetime  format=datetime20. label='DateTime SPIKPA Processed',
	       DTT_SPIKPA_ACKN_DT         datetime  format=datetime20. label='DateTime SPIKPA Acknowledged',
	       DTT_RHBI_EMAIL_RECEIVED    datetime  format=datetime20. label='DateTime RHBI Received Email',
	       VCH_STATUS                 char(20)  label='Matching Result Status',
		   VCH_SUBJECT                char(200) label='SPIKPA Email Subject',
		   VCH_REMARK                 char(500) label='Remark',
	       DTT_SAS_CREATED_DT         datetime  format=datetime20. label='SAS Record Creation DateTime',
	       DTT_SAS_UPD_DT             datetime  format=datetime20. label='SAS Record Update DateTime'
	   );
	quit;

	/* Add indexes for reporting & join performance */
	proc datasets lib=SF nolist;
	   modify SAS_SPIKPA_ALL_DATA;
	   index create VCH_BATCH_NO;
	   index create VCH_COVER_NOTE;
	quit;

	%printLog(03,[INFO]: macro(tbl_SAS_SPIKPA_ALL_DATA) - END);
%mend tbl_SAS_SPIKPA_ALL_DATA;
%printLog(01,[INFO]: SAS_PROGRAM (Initial_Table_Creation) - END - Build function);

/* Execute MACRO (only run it for first time user) */
/*%printLog(01,[INFO]: SAS_PROGRAM (Initial_Table_Creation) - START - Trigger macro(backup_MAST_PROB_SPIKPA);*/
%backup_MAST_PROB_SPIKPA;

/*%printLog(01,[INFO]: SAS_PROGRAM (Initial_Table_Creation) - START - Trigger macro(tbl_SAS_SPIKPA_ALL_DATA);*/
%tbl_SAS_SPIKPA_ALL_DATA;

/*%printLog(01,[INFO]: SAS_PROGRAM (Initial_Table_Creation) - START - Trigger macro(tbl_SAS_SPIKPA_MAST_PROB);*/
%tbl_SAS_SPIKPA_MAST_PROB;


%LET _CLIENTTASKLABEL=;
%LET _CLIENTPROCESSFLOWNAME=;
%LET _CLIENTPROJECTPATH=;
%LET _CLIENTPROJECTPATHHOST=;
%LET _CLIENTPROJECTNAME=;
%LET _SASPROGRAMFILE=;
%LET _SASPROGRAMFILEHOST=;


/*   START OF NODE: General_Definition   */
%LET _CLIENTTASKLABEL='General_Definition';
%LET _CLIENTPROCESSFLOWNAME='[Daily]-Spikpa';
%LET _CLIENTPROJECTPATH='D:\ReconRpt_AlanDesktop.egp';
%LET _CLIENTPROJECTPATHHOST='MYRHB-453228ICN';
%LET _CLIENTPROJECTNAME='ReconRpt_AlanDesktop.egp';
%LET _SASPROGRAMFILE='';
%LET _SASPROGRAMFILEHOST='';

/* Startup GIS connection */
%include "\\10.188.1.93\ins1\INS2-IT-Dev\Integration_COE\6.Intergration_Recon_Report\SAS_Related\sas_connection.txt";

%macro nowTS;
	%sysfunc(putn(%sysfunc(datetime()),datetime23.3))
%mend nowTS;

%let GD_logStatB = [INFO]: SAS_PROGRAM (General_Definition);
%put NOTE: (%nowTS)-&GD_logStatB. - START;
/* Global variables */
%let shrdFldrPth_gen  = %str(\\10.188.1.93\ins1\INS2-IT-Dev\Integration_COE\6.Intergration_Recon_Report\DIAMOND\GENERAL);
%let shrdFldrPth_impt = %str(\\10.188.1.93\ins1\INS2-IT-Dev\Integration_COE\6.Intergration_Recon_Report\DIAMOND\MISC\ReconRptImport\SPIKPA);
%let shrdFldrPth_expt = %str(\\10.188.1.93\ins1\INS2-IT-Dev\Integration_COE\6.Intergration_Recon_Report\DIAMOND\MISC\ReconRptExport\SPIKPA);
%let shrdFldrPth_SAS       = %str(\\10.188.1.93\ins1\INS2-IT-Dev\Integration_COE\6.Intergration_Recon_Report\DIAMOND\MISC\SAS_DIAMOND_EXTRACTION\SPIKPA);

/* Configuration-2 ============================================================================== */
%let DWMY_DATE_FILTER = X; /* T3, D, W, CM, PM, Y, CYPM, X */

%macro get_date_spec_date;
	/* 1. Declare globals */
	%global DWMY_dateFrom DWMY_dateTo;

	/* 2. T-3 logic (last_exec_date, today – 3) */
	%if &DWMY_DATE_FILTER = T3 %then
		%do;
			/* DateTo: shall take T-1 */
			proc sql noprint outobs=1;
				select put((input(last_exec_date,date9.)),date9.) as last_exec_date
					into :DWMY_dateFrom trimmed
						from SF.lastExecDT
						where MODULE = "SPIKPA";
			quit;

			%let DWMY_dateTo = %sysfunc(putn(%sysfunc(today()), date9.));
		%end;

	/* 3. Today only */
	%else %if &DWMY_DATE_FILTER = D %then
		%do;
			%let DWMY_dateFrom = %sysfunc(putn(%sysfunc(today()), date9.));
			%let DWMY_dateTo   = &DWMY_dateFrom;
		%end;

	/* 4. This week */
	%else %if &DWMY_DATE_FILTER = W %then
		%do;
			%let DWMY_dateFrom = %sysfunc(putn(%sysfunc(intnx(week,%sysfunc(today()),0,b)) + 1, date9.));
			%let DWMY_dateTo   = %sysfunc(putn(%sysfunc(intnx(week,%sysfunc(today()),0,e)) + 1, date9.));
		%end;

	/* 5. Current month */
	%else %if &DWMY_DATE_FILTER = CM %then
		%do;
			%let DWMY_dateFrom = %sysfunc(putn(%sysfunc(intnx(month,%sysfunc(today()),0,b)), date9.));
			%let DWMY_dateTo   = %sysfunc(putn(%sysfunc(intnx(month,%sysfunc(today()),0,e)), date9.));
		%end;

	/* 6. Previous month */
	%else %if &DWMY_DATE_FILTER = PM %then
		%do;
			%let DWMY_dateFrom = %sysfunc(putn(%sysfunc(intnx(month,%sysfunc(today()),-1,b)), date9.));
			%let DWMY_dateTo   = %sysfunc(putn(%sysfunc(intnx(month,%sysfunc(today()),-1,e)), date9.));
		%end;

	/* 7. This year */
	%else %if &DWMY_DATE_FILTER = Y %then
		%do;
			%let DWMY_dateFrom = %sysfunc(putn(%sysfunc(intnx(year,%sysfunc(today()),0,b)), date9.));
			%let DWMY_dateTo   = %sysfunc(putn(%sysfunc(intnx(year,%sysfunc(today()),0,e)), date9.));
		%end;

	/* 8. Current year-to-prior month */
	%else %if &DWMY_DATE_FILTER = CYPM %then
		%do;
			%let DWMY_dateFrom = %sysfunc(putn(%sysfunc(intnx(year,%sysfunc(today()),0,b)), date9.));
			%let DWMY_dateTo   = %sysfunc(putn(%sysfunc(intnx(month,%sysfunc(today()),-1,e)), date9.));
		%end;

	/* 9. Explicit override */
	%else %if &DWMY_DATE_FILTER = X %then
		%do;
			%let DWMY_dateFrom = 01NOV2025;
			%let DWMY_dateTo   = 27NOV2025;
		%end;

	%put NOTE: (%nowTS)-[INFO]: macro(get_date_spec_date) - DWMY_dateFrom = &DWMY_dateFrom.;
	%put NOTE: (%nowTS)-[INFO]: macro(get_date_spec_date) - DWMY_dateTo = &DWMY_dateTo.;
%mend get_date_spec_date;
/* ______________________________________________________________________________________________ */


/* ================================================================================================================================ */
/*	@@ Author: AlanChian 
	@@ Created: 17-Oct-2025
	@@ Function Desc: This function provides instructions to either download, delete, amend, replace, or manage the contents of the file.
	@@ Enhancement:
		* [Date]-[Author]-[Description]
-----------------------------------------------------------------------------------------------------------------------------------*/
%macro FileOperation(action=, source=, destination=, param=, param2=, param3=);
	%let logStat = [INFO]: macro(FileOperation);
	%put NOTE: (%nowTS)-&logStat.-Perform File Operation with action = &action. | source = &source. | destination = &destination. | param(amend) = &param. | param2(replace_new_word) = &param2. | param3(replace_old_word) = &param3.;
	
    %if &action = copy %then %do;
        x "cmd /c copy ""&source"" ""&destination""";
    %end;
    %else %if &action = del %then %do;
        x "cmd /c del ""&source""";
    %end;
    %else %if &action = amend %then %do;
        /* Escape special characters in param */
        %let quoted_param = %bquote(&param.);
        x "cmd /c echo &quoted_param. > ""&destination""";
    %end;
    %else %if &action = replace %then %do;
		/*param2 = new word | param3 = old word*/
        x "cmd /c powershell -Command ""(Get-Content -Path '&destination') -replace '&param2.', '&param3.' | Set-Content -Path '&destination'""";
    %end;
    %else %do;
		%put NOTE: (%nowTS)-&logStat.-ERROR: Unsupported action &action. Valid actions are copy, del, amend, replace.;
    %end;

%mend FileOperation;

/* ______________________________________________________________________________________________ */



%LET _CLIENTTASKLABEL=;
%LET _CLIENTPROCESSFLOWNAME=;
%LET _CLIENTPROJECTPATH=;
%LET _CLIENTPROJECTPATHHOST=;
%LET _CLIENTPROJECTNAME=;
%LET _SASPROGRAMFILE=;
%LET _SASPROGRAMFILEHOST=;


/*   START OF NODE: BAT_PS1_SCRIPT   */
%LET _CLIENTTASKLABEL='BAT_PS1_SCRIPT';
%LET _CLIENTPROCESSFLOWNAME='[Daily]-Spikpa';
%LET _CLIENTPROJECTPATH='D:\ReconRpt_AlanDesktop.egp';
%LET _CLIENTPROJECTPATHHOST='MYRHB-453228ICN';
%LET _CLIENTPROJECTNAME='ReconRpt_AlanDesktop.egp';
%LET _SASPROGRAMFILE='';
%LET _SASPROGRAMFILEHOST='';

/* Startup GIS connection */
%include "\\10.188.1.93\ins1\INS2-IT-Dev\Integration_COE\6.Intergration_Recon_Report\SAS_Related\sas_connection.txt";

%macro nowTS;
	%sysfunc(putn(%sysfunc(datetime()),datetime23.3))
%mend nowTS;

%put NOTE: (%nowTS)-[INFO]: (BAT_PS1_SCRIPT) BPS - START;
%put NOTE: (%nowTS)-[INFO]: (BPS) Step 1 To initial WinSCP Tools to call the WinSCP command text file;
/* ================================================================================================================================ */
/*	@@ Author: AlanChian 
	@@ Created: 17-Oct-2025
	@@ Function Desc: Create BAT files - To initial WinSCP Tools to call the WinSCP command text file
	@@ Enhancement:
		* [Date]-[Author]-[Description]
------------------------------------------------------------------------------------------------------------------------------------*/
%macro bat_file_DiamondExtract;
	%put NOTE: (%nowTS)-[INFO]: (BPS) executing macro(bat_file_DiamondExtract) - Create BAT files - To initial WinSCP Tools to call the WinSCP command text file;

	data _null_;
		file "&shrdFldrPth_SAS.\Call_WinSCP_SPIKPA.bat";
		put '@echo off';
		put '"C:\Program Files (x86)\WinSCP\WinSCP.com" /script="' "&shrdFldrPth_SAS.\WinSCP_DiamondExtract.txt" '"';
	run;

%mend bat_file_DiamondExtract;

%put NOTE: (%nowTS)-[INFO]: (BPS) Step 2 Create BAT files - WinSCP command text file for data extraction;
/* ================================================================================================================================ */
/*	@@ Author: AlanChian 
	@@ Created: 17-Oct-2025
	@@ Function Desc: Create BAT files - WinSCP command text file for data extraction
	@@ Enhancement:
		* [Date]-[Author]-[Description]
------------------------------------------------------------------------------------------------------------------------------------*/
%macro bat_file_diamond_extr;
	%put NOTE: (%nowTS)-[INFO]: (BPS) executing macro(bat_file_diamond_extr) - Create BAT files - WinSCP command text file for data extraction;

	data _null_;
		file "&shrdFldrPth_SAS.\WinSCP_DiamondExtract.txt";
		put 'option batch abort';
		put 'option confirm off';
		put 'open sftp://tngwlopr:PCUteam01$%@10.188.4.228/ -timeout=300';
		put;
		put 'put "\\10.188.1.93\ins1\INS2-IT-Dev\Integration_COE\6.Intergration_Recon_Report\SAS_Related\DMD_DataSize_BIGconfig.properties" /usr/IBM/scheduler/UINFD9998B/lib/config.properties';
		put;
		put 'put "' "&shrdFldrPth_SAS.\SQLScript_SPIKPA.txt" '" /usr/IBM/scheduler/UINFD9998B/lib/ReconReport/QRY.txt"';
		put 'call sh /usr/IBM/scheduler/UINFD9998B/UINFD9998B.sh';
		put 'get "/usr/IBM/scheduler/UINFD9998B/lib/ReconReport/1.xlsx" "' "&shrdFldrPth_SAS.\SAS_SPIKPA_REQ" '.xlsx"';
		put 'rm "/usr/IBM/scheduler/UINFD9998B/lib/ReconReport/QRY.txt"';
		put 'rm "/usr/IBM/scheduler/UINFD9998B/lib/ReconReport/1.xlsx"';
		put;
		put 'put "\\10.188.1.93\ins1\INS2-IT-Dev\Integration_COE\6.Intergration_Recon_Report\SAS_Related\DMD_DataSize_SMALLconfig.properties" /usr/IBM/scheduler/UINFD9998B/lib/config.properties';
		put;
		put 'close';
		put 'exit';
	run;

%mend bat_file_diamond_extr;

%put NOTE: (%nowTS)-[INFO]: (BPS) Step 3 Create (SQL queries) for Diamond data extraction using WinSCP tools - Design for (COVER NOTE);
/* ================================================================================================================================ */
/*	@@ Author: AlanChian 
	@@ Created: 23-Jun-2025
	@@ Function Desc: Create (SQL queries) To build the SQL to extract FW SPIKPA raw data from Diamond.
	@@ Enhancement:
		* [Date]-[Author]-[Description]
------------------------------------------------------------------------------------------------------------------------------------*/

%macro Diamond_SQL_script;
	%put NOTE: (%nowTS)-[INFO]: (BPS) executing macro(Diamond_SQL_script) - To build the SQL to extract FW SPIKPA raw data from Diamond;

	data _null_;
		/* Write to external file */
		file "&shrdFldrPth_SAS.\SQLScript_SPIKPA.txt";

		/* Begin writing SQL statement */
		/* MOTOR */
		put "WITH dummy AS (";
			put "SELECT 'DUMMY' as COVERNOTE";
			put ", '' as SPIKPA_BATCH_NO";
			put ", '' as SENT_TO_SPIKPA";
			put ", CAST(NULL AS DATE) AS FW_CREATED";
			put "   FROM DUAL";
		put " )";
		put " SELECT CN.VCH_COVER_NOTE_NO AS COVERNOTE";
			put " , CASE WHEN CN.VCH_SPIKPA_BATCH_NO IS NOT NULL THEN 'IERHB' || CN.VCH_SPIKPA_BATCH_NO";
			put " ELSE CN.VCH_SPIKPA_BATCH_NO END AS SPIKPA_BATCH_NO";
			put " , CN.CHR_IS_SPIKPA_INTEGRATED AS SENT_TO_SPIKPA";
			put " , CN.DTT_CREATED_DATE AS FW_CREATED";
			put " FROM EIS_TRN_NM_CN_FW CN";
			put " INNER JOIN EIS_TRN_FW_MASTER_POL ACTIVE ON ACTIVE.VCH_COVER_NOTE_NO = CN.VCH_COVER_NOTE_NO";
			put " INNER JOIN EIS_MST_OTS_CLASS ON EIS_MST_OTS_CLASS.NUM_CLASS_ID = CN.NUM_CLASS_ID";
			put " INNER JOIN EIS_MST_FW_EMPLOYER_TYPE EMPTYPE ON EMPTYPE.NUM_FW_EMPLOYER_ID = CN.NUM_EMPLOYER_ID";
			put " INNER JOIN EIS_MST_OTS_STATE STATE ON STATE.NUM_STATE_ID = CN.NUM_STATE_ID";
			put " INNER JOIN EIS_MST_CIS_AGENT AGENT ON AGENT.NUM_AGENT_ID = CN.NUM_AGENT_ID";
			put " INNER JOIN EIS_MST_OTS_FW_BUSINESS_NATURE NATURE ON NATURE.NUM_NATURE_OF_BUSS_ID = CN.NUM_NATURE_OF_BUSS_ID";
			put " INNER JOIN EIS_GENERAL_PARAMETERS ON EIS_GENERAL_PARAMETERS.NUM_GENERAL_PARAM_ID = 32";
			put " WHERE EIS_MST_OTS_CLASS.VCH_CLASS_CODE IN ('FWH') AND CN.NUM_COVER_NOTE_STATUS_ID IN (1,3)";
			put " AND NUM_COVER_NOTE_TYPE_ID IN (35,36)";
			PUT " AND (TO_DATE(CN.DTT_CREATED_DATE,'DD-MM-RRRR') BETWEEN TO_DATE('&DWMY_dateFrom.','DD-MM-RRRR') AND TO_DATE('&DWMY_dateTo.','DD-MM-RRRR'))";
	run;

%mend Diamond_SQL_script;


%put NOTE: (%nowTS)-[INFO]: (BPS) Step 4 Create BAT files - To initial window PowerShell platform for outlook ps1 program execution;
/* ================================================================================================================================ */
/*	@@ Author: AlanChian 
	@@ Created: 17-Oct-2025
	@@ Function Desc: Create BAT files - To initial window PowerShell platform for outlook ps1 program execution.
	@@ Enhancement:
		* [Date]-[Author]-[Description]
------------------------------------------------------------------------------------------------------------------------------------*/
%macro bat_file_callPS1;
	%put NOTE: (%nowTS)-[INFO]: (BPS) executing macro(bat_file_callPS1) - Create BAT files - To initial window PowerShell platform for outlook ps1 program execution;

    data _null_;
        file "&shrdFldrPth_SAS.\check_spikpa_mail.bat";
        put '@echo off';
        put 'REM === check_spikpa_mail.bat ===';
        put 'REM  %1 = DATEFROM passed from SAS';
        put 'REM  %2 = DATETO passed from SAS';
        put 'REM  %3 = OUTPUTPATH passed from SAS';
        put 'set DATEFROM=%1';
        put 'set DATETO=%2';
        put 'set OUTPUTPATH=%3';
        put 'echo [INFO] DATEFROM received: %DATEFROM%';
        put 'echo [INFO] DATETO received  : %DATETO%';
        put 'echo [INFO] OUTPUTPATH received  : %OUTPUTPATH%';
        put;
        put 'REM Pass all arguments to the PowerShell script';
        /* Dynamically inject SAS folder path & log redirection */
        put "powershell.exe -ExecutionPolicy Bypass -File ""&shrdFldrPth_SAS.\\check_spikpa_mail.ps1"" -DateFrom ""%DATEFROM%"" -DateTo ""%DATETO%"" -OutputPath ""%OUTPUTPATH%"" > ""&shrdFldrPth_SAS.\\check_spikpa_mail_run.log"" 2>&1";
        /* optional: enable pause for debugging */
        *put 'pause';
    run;

%mend bat_file_callPS1;


%put NOTE: (%nowTS)-[INFO]: (BPS) Step 5 Create BAT files - outlook ps1 file command to extract email content info;
/* ================================================================================================================================ */
/*	@@ Author: AlanChian 
	@@ Created: 17-Oct-2025
	@@ Function Desc: Create BAT files - outlook ps1 file command to extract email content info.
	@@ Enhancement:
		* [Date]-[Author]-[Description]
------------------------------------------------------------------------------------------------------------------------------------*/
%macro ps1_file_emailExtract;
    %put NOTE: (%nowTS)-[INFO]: (BPS) executing macro(ps1_file_emailExtract) - Create BAT files - outlook ps1 file command to extract email content info;

    data _null_;
        file "&shrdFldrPth_SAS.\check_spikpa_mail.ps1" lrecl=4000;

        put '# ===== check_spikpa_mail.ps1 (Final Safe Version with Date Filter & Multi-Batch Support) =====';
        put;
        put 'param(';
        put '    [string]$DateFrom,   # date passed in from SAS (e.g., "14OCT2025:13:02:08")';
		put '    [string]$DateTo,     # date passed in from SAS (e.g., "14OCT2025:13:02:08")';
		put '    [string]$OutputPath  # Document output path';
        put ')';
        put;
		put 'Write-Host "Parameter received - From: $DateFrom  To: $DateTo"';
        put;
        put '# --- Parse SAS datetime strings (optional DateTo) ---';
        put 'try {';
        put '    # --- Step 0: Parse SAS datetime strings (fixed format ddMMMyyyy) ---';
        put '    $cutoffFrom = $null';
        put '    $cutoffTo   = $null';
        put '    $parseFormat = ''ddMMMyyyy''';
        put;
        put '    if ($DateFrom) {';
        put '        $DateFrom = $DateFrom.ToUpper()';
        put '        $cutoffFrom = [datetime]::ParseExact(';
        put '            $DateFrom,';
        put '            $parseFormat,';
        put '            [System.Globalization.CultureInfo]::InvariantCulture';
        put '        )';
        put '    }';
        put;
        put '    if ($DateTo) {';
        put '        $DateTo = $DateTo.ToUpper()';
        put '        $cutoffTo = [datetime]::ParseExact(';
        put '            $DateTo,';
        put '            $parseFormat,';
        put '            [System.Globalization.CultureInfo]::InvariantCulture';
        put '        )';
		put '        $cutoffTo = $cutoffTo.AddDays(1)   # <--- Add 1 day here';
        put '    } else {';
        put '        $cutoffTo = Get-Date';
        put '        Write-Host "No DateTo provided - using current time as upper limit ($cutoffTo)"';
        put '    }';
        put;
        put '    Write-Host "Extracting emails between $cutoffFrom and $cutoffTo"';
        put '}';
        put 'catch {';
        put '    Write-Host "Unable to parse date(s). Extracting all emails instead."';
        put '    $cutoffFrom = $null';
        put '    $cutoffTo   = $null';
        put '}';
        put;
        put '# --- Step 1: Connect to Outlook ---';
        put '$outlook   = New-Object -ComObject Outlook.Application';
        put '$namespace = $outlook.GetNamespace("MAPI")';
        put '$mailbox   = $namespace.Folders.Item(1)';
        put '$inbox     = $namespace.GetDefaultFolder(6)   # 6 = Inbox';
        put;
        put '# --- Step 2: Locate "RHB Mail Folder\Spikpa" ---';
        put 'try {';
        put '    $spikpaFolder = $mailbox.Folders.Item("RHB Mail Folder").Folders.Item("Spikpa")';
        put '    Write-Host "Found Spikpa folder: $($spikpaFolder.FolderPath)"';
        put '} catch {';
        put '    Write-Host "Unable to find ''RHB Mail Folder\\Spikpa''. Only Inbox will be used."';
        put '    $spikpaFolder = $null';
        put '}';
        put;
        put '# --- Step 3: Collect emails from Inbox and Spikpa folders ---';
        put '$emails = @()';
        put;
        put '# Inbox';
        put 'try {';
        put '    $inboxItems = @($inbox.Items | Where-Object {';
        put '        $_.SenderEmailAddress -like "*spikpa@protecthealth.com.my" -and';
		put '        (';
        put '            $_.Subject -like "SPIKPA - Acknowledgement For Batch*" -or';
		put '            $_.Subject -like "*Not In Sequence*"';
		put '        ) -and';
        put '        (';
        put '            ($cutoffFrom -eq $null -or $_.ReceivedTime -ge $cutoffFrom) -and';
        put '            ($cutoffTo   -eq $null -or $_.ReceivedTime -le $cutoffTo)';
        put '        )';
        put '    })';
        put '    if ($inboxItems.Count -gt 0) {';
        put '        Write-Host "Found $($inboxItems.Count) emails in Inbox"';
        put '        $emails += $inboxItems';
        put '    }';
        put '} catch { Write-Host "Error reading Inbox: $_" }';
        put;
        put '# Spikpa folder';
        put 'try {';
        put '    if ($spikpaFolder -ne $null) {';
        put '        $spikpaItems = @($spikpaFolder.Items | Where-Object {';
        put '            $_.SenderEmailAddress -like "*spikpa@protecthealth.com.my" -and';
		put '        (';
        put '            $_.Subject -like "SPIKPA - Acknowledgement For Batch*" -or';
		put '            $_.Subject -like "*Not In Sequence*"';
		put '        ) -and';
        put '            (';
        put '                ($cutoffFrom -eq $null -or $_.ReceivedTime -ge $cutoffFrom) -and';
        put '                ($cutoffTo   -eq $null -or $_.ReceivedTime -le $cutoffTo)';
        put '            )';
        put '        })';
        put '        if ($spikpaItems.Count -gt 0) {';
        put '            Write-Host "Found $($spikpaItems.Count) emails in Spikpa folder"';
        put '            $emails += $spikpaItems';
        put '        }';
        put '    }';
        put '} catch { Write-Host "Error reading Spikpa folder: $_" }';
        put;
        put '# --- Step 4: Remove duplicate emails by EntryID ---';
        put 'if ($emails.Count -gt 0) {';
        put '    Write-Host "Total emails before deduplication: $($emails.Count)"';
        put '    $emails = $emails | Sort-Object EntryID -Unique';
        put '    Write-Host "Unique emails after deduplication: $($emails.Count)"';
        put '} else { Write-Host "No emails found matching criteria." }';
        put;
        put '# --- Step 5: Sort by ReceivedTime descending ---';
        put '$emails = $emails | Sort-Object ReceivedTime -Descending';
        put;
		put '# --- Step 6: Extract batch data from each email ---';
		put '$results = @()';
		put 'foreach ($mail in $emails) {';
		put '    $subject  = $mail.Subject';
		put '    $received = $mail.ReceivedTime';
		put '    $htmlbody = $mail.HTMLBody';
		put;
		put '    if ($subject -like "*SPIKPA - Acknowledgement For Batch*") {';
		put '        # Case 1: Normal acknowledgement - parse HTML body';
		put '        $plain = $htmlbody `';
		put '            -replace ''<[^>]+>'', '' '' `';
		put '            -replace ''&nbsp;'', '' '' `';
		put '            -replace ''\s+'', '' '' `';
		put '            -replace ''Caution! External email.*?Careline\.'', '''' `';
		put '            -replace ''Converted from text/plain format'', '''' `';
		put '            -replace ''FONT SIZE=\d+'', '''' `';
		put '            -replace ''DOCTYPE HTML.*?BODY>'', ''''';
		put;         
		put '        Write-Host "`n--- CLEANED EMAIL CONTENT ---"';
		put '        Write-Host ($plain.Substring(0, [Math]::Min($plain.Length, 300))) "..."';
		put;         
		put '        # --- Regex for multiple batch lines ---';
		put '        $pattern = ''([A-Z0-9]{6,})\s+(\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}).*?(\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}).*?(\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2})''';
		put '        $matchesAll = [regex]::Matches($plain, $pattern, ''Singleline'')';
		put '        # --- Regex for multiple batch lines ---';
		put;         
		put '        if ($matchesAll.Count -gt 0) {';
		put '            foreach ($m in $matchesAll) {';
		put '                $batch         = $m.Groups[1].Value';
		put '                $dt_email      = $m.Groups[2].Value';
		put '                $dt_processing = $m.Groups[3].Value';
		put '                $dt_ack        = $m.Groups[4].Value';
		put;         
		put '                Write-Host "Batch: $batch | Ack: $dt_ack"';
		put;         
		put '                $results += [PSCustomObject]@{';
		put '                    ReceivedTime   = $received';
		put '                    Subject        = $subject';
		put '                    BatchNo        = $batch';
		put '                    EmailReceived  = $dt_email';
		put '                    ProcessingTime = $dt_processing';
		put '                    AckTime        = $dt_ack';
		put '                    Status         = "SUCCESS"';
		put '                }';
		put '            }';
		put '        } else {';
		put '            Write-Host "No batch info found for subject: $subject"';
		put '        }';
		put '    } elseif ($subject -like ''*Not In Sequence*'') {';
		put '        # Case 2: Not In Sequence - extract only batch number from subject';
		put '        $batch = ""';
		put '        $regexBatch = [regex]::Match($subject, ''IERHB\d+'')';
		put '        if ($regexBatch.Success) {';
		put '            $batch = $regexBatch.Value';
		put '            Write-Host ("Found Not In Sequence batch: " + $batch)';
		put '        } else {';
		put '            Write-Host ("No batch number found in Not In Sequence subject: " + $subject)';
		put '        }';
		put;
		put '        $results += [PSCustomObject]@{';
		put '            ReceivedTime   = $received';
		put '            Subject        = $subject';
		put '            BatchNo        = $batch';
		put '            EmailReceived  = ""';
		put '            ProcessingTime = ""';
		put '            AckTime        = ""';
		put '            Status         = "FAILURE"';
		put '        }';
		put '    } else {';
		put '        Write-Host ("Skipped email not matching known patterns: " + $subject)';
		put '    }';
		put '}';
		put;
		put '# --- Step 6B: Search by Batch Numbers from list file ---';
		put '$batchFile = "$OutputPath\batch_list.txt"';
		put 'if (Test-Path $batchFile) {'; 
		put '    $batchList = Get-Content $batchFile | Where-Object {$_ -match "IERHB"} | Sort-Object -Unique';
		put '    Write-Host ("Loaded " + $batchList.Count + " batch numbers from list file")';
		put '    $oneMonthAgo = (Get-Date).AddMonths(-1)';
		put '    $emails2 = @()';
		put;
		put '    # Collect emails from Inbox + Spikpa within 1 month window';
		put '    $emailPool = @()';
		put '    $emailPool += $inbox.Items | Where-Object {$_.ReceivedTime -ge $oneMonthAgo}';
		put '    if ($spikpaFolder -ne $null) {';
		put '        $emailPool += $spikpaFolder.Items | Where-Object {$_.ReceivedTime -ge $oneMonthAgo}';
		put '    }';
		put;
		put '    $foundBatches = @()';
		put;
		put '    foreach ($mail in $emailPool) {'; 
		put '        $body = $mail.HTMLBody'; 
		put '        foreach ($bno in $batchList) {'; 
		put '            if ($body -match $bno) {'; 
		put '                Write-Host ("Found batch " + $bno + " in email: " + $mail.Subject)'; 
		put '                $results += [PSCustomObject]@{';
		put '                    ReceivedTime   = $mail.ReceivedTime';
		put '                    Subject        = $mail.Subject';
		put '                    BatchNo        = $bno';
		put '                    EmailReceived  = ""';
		put '                    ProcessingTime = ""';
		put '                    AckTime        = ""';
		put '                    Status         = "SUCCESS"';
		put '                }';
		put '                $foundBatches += $bno';   /* mark as found */
		put '                break;'; 
		put '            }';
		put '        }';
		put '    }';
		put '# ------ Add FAILURE rows for batches not found in any email';
		put '    foreach ($bno in $batchList) {';
        put '        if ($foundBatches -notcontains $bno) {'; 
        put '            Write-Host ("Batch " + $bno + " not found in any email - marking as FAILURE")';
        put '            $results += [PSCustomObject]@{';
        put '                ReceivedTime   = $null';
        put '                Subject        = ""';
        put '                BatchNo        = $bno';
        put '                EmailReceived  = ""';
        put '                ProcessingTime = ""';
        put '                AckTime        = ""';
        put '                Status         = "FAILURE"';
        put '            }';
        put '        }';
        put '    }';
        put;
        put '} else {'; 
        put '    Write-Host "No batch_list.txt found — skipping batch-based search."'; 
        put '}';
        put;
		put '# --- Step 7: Deduplicate and export (keep latest by Subject) ---';
		put '$xlsxPath = Join-Path $OutputPath ''SAS_SPIKPA_RESP.xlsx''';
		put;
		put 'if ($results.Count -gt 0) {';
		put '    # Sort by BatchNo + ReceivedTime descending so latest is first';
		put '    $results = $results | Sort-Object BatchNo, ReceivedTime -Descending';
		put;
		put '    # Group by BatchNo and keep only the first (latest) record';
		put '    $unique = @()';
		put '    $seen = @{}';
		put '    foreach ($r in $results) {';
		put '        if (-not $seen.ContainsKey($r.BatchNo)) {';
		put '            $seen[$r.BatchNo] = $true';
		put '            $unique += $r';
		put '        }';
		put '    }';
		put;
		put '    $results = $unique';
		put '    Write-Host ("Unique transactions after BatchNo dedup: " + $results.Count)';
		put;
		put '    # Save to Excel (same as before)';
		put '    $excel = New-Object -ComObject Excel.Application';
		put '    $excel.Visible = $false';
		put '    $excel.DisplayAlerts = $false';
		put '    try {';
		put '        if (Test-Path $xlsxPath) { Remove-Item -Path $xlsxPath -Force -ErrorAction SilentlyContinue }';
		put '        $wb = $excel.Workbooks.Add()';
		put '        $sh = $wb.Worksheets.Item(1)';
		put '        $sh.Name = "SPIKPA_Data"';
		put;
		put '        $headers = @("ReceivedTime","Subject","BatchNo","EmailReceived","ProcessingTime","AckTime","Status")';
		put '        for ($i = 0; $i -lt $headers.Count; $i++) { $sh.Cells.Item(1, $i + 1) = $headers[$i] }';
		put '        $r = 2';
		put '        foreach ($row in $results) {';
		put '            $sh.Cells.Item($r,1) = $row.ReceivedTime';
		put '            $sh.Cells.Item($r,2) = $row.Subject';
		put '            $sh.Cells.Item($r,3) = $row.BatchNo';
		put '            $sh.Cells.Item($r,4) = $row.EmailReceived';
		put '            $sh.Cells.Item($r,5) = $row.ProcessingTime';
		put '            $sh.Cells.Item($r,6) = $row.AckTime';
		put '            $sh.Cells.Item($r,7) = $row.Status';
		put '            $r++';
		put '        }';
		put '        $sh.Rows.Item(1).Font.Bold = $true';
		put '        $sh.Columns.AutoFit()';
		put '        $wb.SaveAs($xlsxPath)';
		put '        $wb.Close($true)';
		put '        Write-Host ("Exported " + $results.Count + " unique record(s) to " + $xlsxPath)';
		put '    } catch {';
		put '        Write-Host ("Error exporting to Excel: " + $_.Exception.Message)';
		put '    } finally {';
		put '        try { $excel.Quit() } catch {}';
		put '        [System.Runtime.Interopservices.Marshal]::ReleaseComObject($excel) | Out-Null';
		put '        [gc]::Collect(); [gc]::WaitForPendingFinalizers()';
		put '    }';
		put '} else {';
		put '    Write-Host "No data to export. Creating empty Excel file."';
		put '    "" | Out-File $xlsxPath';
		put '}';

		/*Below code commented for CSV format export*/

/*        put '# --- Step 7: Deduplicate and export ---';*/
/*        put '$csvPath = "$OutputPath\check_spikpa_mail.csv"';*/
/*        put;*/
/*        put 'if ($results.Count -gt 0) {';*/
/*        put '    $results = $results | Sort-Object BatchNo, AckTime -Unique';*/
/*        put '    Write-Host "Unique transactions before export: $($results.Count)"';*/
/*        put '    $results | Export-Csv $csvPath -NoTypeInformation -Encoding UTF8';*/
/*        put '    Write-Host "Exported $($results.Count) record(s) to $csvPath"';*/
/*        put '} else {';*/
/*        put '    Write-Host "No data to export. Creating empty file."';*/
/*        put '    "" | Out-File $csvPath';*/
/*        put '}';*/
/*        put;*/
/*        put 'Write-Host "=== SPIKPA Email Extraction Completed ==="';*/

    run;

%mend ps1_file_emailExtract;


%put NOTE: (%nowTS)-[INFO]: (BPS) Step 6 Create existing problematic list files - To handle recycle of checking for previous failure batch number;
/* ================================================================================================================================ */
/*	@@ Author: AlanChian 
	@@ Created: 17-Oct-2025
	@@ Function Desc: Create existing problematic list files - To handle recycle of checking for previous failure batch number
	@@ Enhancement:
		* [Date]-[Author]-[Description]
------------------------------------------------------------------------------------------------------------------------------------*/
%macro existing_problist;
	%put NOTE: (%nowTS)-[INFO]: (BPS) executing macro(existing_problist) - Create existing problematic list files - To handle recycle of checking for previous failure batch number;

	proc sql noprint;
		select distinct VCH_BATCH_NO
			into :batch_list separated by ','
				from SF.SAS_SPIKPA_MAST_PROB;
	quit;

	/* Count comma separated items safely */
	%let n = %sysfunc(countw(%superq(batch_list), %str(,)));

	data _null_;
		file "&shrdFldrPth_SAS.\batch_list.txt";

		%do i = 1 %to &n;
			put "%scan(%superq(batch_list),&i,%str(,))";
		%end;
	run;

%mend existing_problist;


%put NOTE: (%nowTS)-[INFO]: (BPS) Step 7 Perform deletion to [SF.SAS_SPIKPA_MAST_PROB];
/* ================================================================================================================================ */
/*	@@ Author: AlanChian 
	@@ Created: 17-Oct-2025
	@@ Function Desc: Step 7 Perform deletion to [SF.SAS_SPIKPA_MAST_PROB]
	@@ Enhancement:
		* [Date]-[Author]-[Description]
------------------------------------------------------------------------------------------------------------------------------------*/
%macro clean_mast_problist;
	%put NOTE: (%nowTS)-[INFO]: (BPS) executing macro(clean_mast_problist) - Step 7 Perform deletion to [SF.SAS_SPIKPA_MAST_PROB];

	proc sql noprint;
		delete from SF.SAS_SPIKPA_MAST_PROB;
	quit;

%mend clean_mast_problist;

%LET _CLIENTTASKLABEL=;
%LET _CLIENTPROCESSFLOWNAME=;
%LET _CLIENTPROJECTPATH=;
%LET _CLIENTPROJECTPATHHOST=;
%LET _CLIENTPROJECTNAME=;
%LET _SASPROGRAMFILE=;
%LET _SASPROGRAMFILEHOST=;


/*   START OF NODE: Diamond Extraction   */
%LET _CLIENTTASKLABEL='Diamond Extraction';
%LET _CLIENTPROCESSFLOWNAME='[Daily]-Spikpa';
%LET _CLIENTPROJECTPATH='D:\ReconRpt_AlanDesktop.egp';
%LET _CLIENTPROJECTPATHHOST='MYRHB-453228ICN';
%LET _CLIENTPROJECTNAME='ReconRpt_AlanDesktop.egp';
%LET _SASPROGRAMFILE='';
%LET _SASPROGRAMFILEHOST='';

%macro nowTS;
	%sysfunc(putn(%sysfunc(datetime()),datetime23.3))
%mend nowTS;

/* ================================================================================================================================ */

/*	@@ Author: AlanChian 
@@ Created: 17-Oct-2025
@@ Function Desc: This is the main feature to start for Diamond execution procedure
@@ Enhancement:
* [Date]-[Author]-[Description]
-----------------------------------------------------------------------------------------------------------------------------------*/
%macro perform_Extraction;
	/*	Preparation Stage ------------------- */
	%get_date_spec_date;
	%bat_file_DiamondExtract;
	%bat_file_diamond_extr;
	%Diamond_SQL_script;
	%existing_problist;
	%bat_file_callPS1;
	%ps1_file_emailExtract;
/*	%clean_mast_problist;*/

	/*	Execution Stage ------------------- */
	/* Diamond Extraction */
	%let execPathDiamond = &shrdFldrPth_SAS.\Call_WinSCP_SPIKPA.bat;
	%put NOTE: execPathDiamond = &execPathDiamond.;
	x &execPathDiamond.;

	/* Email Extraction */
	%let execPath = %sysfunc(quote(%sysfunc(catx(%str( ), 
		&shrdFldrPth_SAS.\check_spikpa_mail.bat, 
		&DWMY_dateFrom., 
		&DWMY_dateTo., 
		&shrdFldrPth_SAS.))));
	%put NOTE: execPath = &execPath.;
	x &execPath.;

%mend perform_Extraction;
/* ================================================================================================================================ */

/* Calling macro ------------------- */
%perform_Extraction;

%LET _CLIENTTASKLABEL=;
%LET _CLIENTPROCESSFLOWNAME=;
%LET _CLIENTPROJECTPATH=;
%LET _CLIENTPROJECTPATHHOST=;
%LET _CLIENTPROJECTNAME=;
%LET _SASPROGRAMFILE=;
%LET _SASPROGRAMFILEHOST=;


/*   START OF NODE: Reconciliation_Process   */
%LET _CLIENTTASKLABEL='Reconciliation_Process';
%LET _CLIENTPROCESSFLOWNAME='[Daily]-Spikpa';
%LET _CLIENTPROJECTPATH='D:\ReconRpt_AlanDesktop.egp';
%LET _CLIENTPROJECTPATHHOST='MYRHB-453228ICN';
%LET _CLIENTPROJECTNAME='ReconRpt_AlanDesktop.egp';
%LET _SASPROGRAMFILE='';
%LET _SASPROGRAMFILEHOST='';

/* Startup GIS connection */
%include "\\10.188.1.93\ins1\INS2-IT-Dev\Integration_COE\6.Intergration_Recon_Report\SAS_Related\sas_connection.txt";

%macro nowTS;
	%sysfunc(putn(%sysfunc(datetime()),datetime23.3))
%mend nowTS;
%put NOTE: (%nowTS)-[INFO]: (Reconciliation_Process) RSP - START;
%put NOTE: (%nowTS)-[INFO]: (RSP) Step 1 Perform Transaction Matching Procedure;
PROC SQL noprint;

	INSERT INTO SF.SAS_SPIKPA_ALL_DATA 
		SELECT DISTINCT
			REQ.SPIKPA_BATCH_NO AS SPIKPA_BATCH_NO
			, REQ.COVERNOTE AS COVERNOTE
			, REQ.SENT_TO_SPIKPA AS RHBI_SENT_TO_SPIKPA
			, 
		CASE 
			WHEN RESP.BatchNo IS NOT NULL THEN 'Y' 
			ELSE 'N' 
		END 
	AS SPIKPA_REPLY_IND
		, REQ.FW_CREATED AS RHBI_CREATION_DATE
		, RESP.EmailReceived AS SPIKPA_EMAIL_RECEIVED_DT
		, RESP.ProcessingTime AS SPIKPA_PROCESS_DT
		, RESP.AckTime AS SPIKPA_ACKNOWLEDGEMENT_DT
		, RESP.ReceivedTime AS RHBI_EMAIL_RECEVIED_DT
		, CASE WHEN REQ.SENT_TO_SPIKPA = 'N' THEN 'PENDING'
			ELSE CASE WHEN (RESP.BatchNo IS NULL AND (put(today(), date9.) = put(datepart(REQ.FW_CREATED), date9.))) THEN 'PENDING'
				ELSE CASE WHEN RESP.BatchNo IS NULL THEN 'FAILED' 
					ELSE CASE WHEN RESP.Status = 'FAILURE' THEN 'FAILED'
						ELSE 'COMPLETED' END END END END AS STATUS
		, RESP.Subject AS EMAIL_SUBJECT
		, CASE WHEN REQ.SENT_TO_SPIKPA = 'N' THEN 'Not Yet Send From DIAMOND'
			ELSE CASE WHEN (RESP.BatchNo IS NULL AND (put(today(), date9.) = put(datepart(REQ.FW_CREATED), date9.))) THEN 'TRN Created Today, pending SPIKPA Email'
				ELSE CASE WHEN RESP.BatchNo IS NULL THEN 'SPIKPA Email Not Received' 
					ELSE CASE WHEN RESP.Status = 'FAILURE' THEN 'SPIKPA Email Return Failure'
						ELSE '-' END END END END AS REMARK
		, datetime() AS SAS_CREATED_DT format=datetime.
		, datetime() AS SAS_UPD_DT format=datetime.
	FROM WORK.SAS_SPIKPA_REQ REQ
		LEFT JOIN WORK.SAS_SPIKPA_RESP RESP ON REQ.SPIKPA_BATCH_NO = RESP.BatchNo;
			/*ORDER BY REQ.SPIKPA_BATCH_NO, REQ.SENT_TO_SPIKPA, calculated SPIKPA_REPLY_IND, REQ.COVERNOTE*/
	;
QUIT;

%put NOTE: (%nowTS)-[INFO]: (RSP) Step 2 To clone problematic transactions into the Master Problematic Table for continuous monitoring;
PROC SQL noprint;
		


	INSERT INTO SF.SAS_SPIKPA_MAST_PROB
		SELECT
			VCH_BATCH_NO
			,VCH_COVER_NOTE
			,VCH_DIAMOND_SENT_TO_SPIKPA
			,VCH_SPIKPA_REPLY_IND
			,DTT_RHBI_TRN_CREATED
			,DTT_SPIKPA_EMAIL_RECEIVED
			,DTT_SPIKPA_PROCESS_DT
			,DTT_SPIKPA_ACKN_DT
			,DTT_RHBI_EMAIL_RECEIVED
			,VCH_STATUS
			,VCH_SUBJECT
			,VCH_REMARK
			,DTT_SAS_CREATED_DT
			,DTT_SAS_UPD_DT
		FROM SF.SAS_SPIKPA_ALL_DATA
			WHERE VCH_STATUS NOT IN ('COMPLETED');
QUIT;

%put NOTE: (%nowTS)-[INFO]: (Reconciliation_Process) RSP - END;

%LET _CLIENTTASKLABEL=;
%LET _CLIENTPROCESSFLOWNAME=;
%LET _CLIENTPROJECTPATH=;
%LET _CLIENTPROJECTPATHHOST=;
%LET _CLIENTPROJECTNAME=;
%LET _SASPROGRAMFILE=;
%LET _SASPROGRAMFILEHOST=;


/*   START OF NODE: EXPORT   */
%LET _CLIENTTASKLABEL='EXPORT';
%LET _CLIENTPROCESSFLOWNAME='[Daily]-Spikpa';
%LET _CLIENTPROJECTPATH='D:\ReconRpt_AlanDesktop.egp';
%LET _CLIENTPROJECTPATHHOST='MYRHB-453228ICN';
%LET _CLIENTPROJECTNAME='ReconRpt_AlanDesktop.egp';
%LET _SASPROGRAMFILE='';
%LET _SASPROGRAMFILEHOST='';

/* Startup GIS connection */
%include "\\10.188.1.93\ins1\INS2-IT-Dev\Integration_COE\6.Intergration_Recon_Report\SAS_Related\sas_connection.txt";

%macro nowTS;
	%sysfunc(putn(%sysfunc(datetime()),datetime23.3))
%mend nowTS;

%put NOTE: (%nowTS)-[INFO]: (Export) Expr - START;
%put NOTE: (%nowTS)-[INFO]: (Export) Build excel structure for Summary (level-1 & level-1 & detail);
/* ================================================================================================================================ */
/*	@@ Author: AlanChian 
	@@ Created: 22-Oct-2025
	@@ Function Desc: 
		1. Export into Excel "Summary" tab.
		2. Export into Excel "Detail" tab.
	@@ Enhancement:
		* [Date]-[Author]-[Description]
------------------------------------------------------------------------------------------------------------------------------------*/
ODS excel File="&shrdFldrPth_expt.\SPIKPA_Export_File_%sysfunc(date(),date9.).xlsx"
OPTIONS(
	SHEET_NAME="Summary" 
	EMBEDDED_TITLES="YES" 
	SHEET_INTERVAL="NONE"
	ABSOLUTE_COLUMN_WIDTH="25, 50, 10"
);

PROC SQL;
	TITLE1 'SPIKPA TRANSACTION RANGE - ' &DWMY_dateFrom. ' TO ' &DWMY_dateTo.;
	TITLE2 'FIRST LEVEL OF SUMMARY STATISTIC';

	SELECT 
		VCH_STATUS
		, COUNT(1)
	FROM SF.SAS_SPIKPA_ALL_DATA 
		GROUP BY VCH_STATUS;
QUIT;


PROC SQL;
	TITLE1 'SECOND LEVEL OF SUMMARY STATISTIC';
	SELECT 
		VCH_STATUS
		, VCH_REMARK
		, COUNT(1) AS COUNT
	FROM SF.SAS_SPIKPA_MAST_PROB
		GROUP BY VCH_STATUS, VCH_REMARK;
QUIT;


ODS EXCEL
OPTIONS(
	SHEET_NAME="Detail"
	SHEET_INTERVAL="PROC"
	FROZEN_HEADERS="YES"
	AUTOFILTER="ALL"
	EMBEDDED_TITLES="NO"
	GRIDLINES="YES"
/*	ABSOLUTE_COLUMN_WIDTH="10, 10, 10, 30, 30, 30, 30, 30, 30, 30, 5, 13, 13, 13, 10, 5, 15, 15, 15, 22, 22, 22, 22, 22"*/
);

PROC SQL;
	TITLE1 'DETAILS INFORMATION - FOR PROBLEMATIC TRANSACTION ONLY';
	SELECT * FROM SF.SAS_SPIKPA_MAST_PROB
		ORDER BY VCH_STATUS, DTT_RHBI_TRN_CREATED;
QUIT;


ODS EXCEL CLOSE;

%put NOTE: (%nowTS)-[INFO]: (Export) Expr - END;

%LET _CLIENTTASKLABEL=;
%LET _CLIENTPROCESSFLOWNAME=;
%LET _CLIENTPROJECTPATH=;
%LET _CLIENTPROJECTPATHHOST=;
%LET _CLIENTPROJECTNAME=;
%LET _SASPROGRAMFILE=;
%LET _SASPROGRAMFILEHOST=;


/*   START OF NODE: EMAIL   */
%LET _CLIENTTASKLABEL='EMAIL';
%LET _CLIENTPROCESSFLOWNAME='[Daily]-Spikpa';
%LET _CLIENTPROJECTPATH='D:\ReconRpt_AlanDesktop.egp';
%LET _CLIENTPROJECTPATHHOST='MYRHB-453228ICN';
%LET _CLIENTPROJECTNAME='ReconRpt_AlanDesktop.egp';
%LET _SASPROGRAMFILE='';
%LET _SASPROGRAMFILEHOST='';

/* Startup GIS connection */
%include "\\10.188.1.93\ins1\INS2-IT-Dev\Integration_COE\6.Intergration_Recon_Report\SAS_Related\sas_connection.txt";

%macro nowTS;
	%sysfunc(putn(%sysfunc(datetime()),datetime23.3))
%mend nowTS;

%put NOTE: (%nowTS)-[INFO]: (Email) EML - START;
%put NOTE: (%nowTS)-[INFO]: (EML) Build excel structure for Summary (level-1 & level-1 & detail);

/* Step 1: Get the count from problematic table [Status not in (COMPLETED)]*/
proc sql noprint;
    select COUNT(DISTINCT VCH_BATCH_NO) 
    into :count_status
    from SF.SAS_SPIKPA_MAST_PROB;
quit;

/* Step 2: Get the count from problematic table [Status in (FAILED) only]*/
proc sql noprint;
    select COUNT(DISTINCT VCH_BATCH_NO) 
    into :count_status_failed
    from SF.SAS_SPIKPA_MAST_PROB
	where VCH_STATUS NOT IN ('PENDING');
quit;

proc sql noprint;
    select VCH_STATUS, count(*)
    into :status1-:status999, :count1-:count999
    from SF.SAS_SPIKPA_ALL_DATA
    group by VCH_STATUS;
    %let status_total = &sqlobs;
quit;

%macro Email_Process_GIS;
    %put NOTE: (%nowTS)-[INFO]: EML - To build the email main body content;

    /* Step 1: Conditional logic for email settings */
    %if &count_status = 0 %then %do;
        %let _subject    = [SASBot] SUCCESS - SPIKPA Statistic Healthy With No Issue;
        %let _importance = normal;
        %let _to         = "chian.weilon@rhbgroup.com" "swapnil.prakash.bidwai@rhbgroup.com";
        %let _cc         = "chong.chee.lon@rhbgroup.com" 
                           "RHBInsurance-CUSTCARE@rhbbank.com.my";
        %let _bcc        = "melissa.ong@rhbgroup.com";
    %end;
	%else %if &count_status_failed > 0 %then %do;
		%let _subject    = [SASBot] FAILURE! - One/More SPIKPA Integration Failure;
        %let _importance = high;
        %let _to         = "jeeva.rajan.subramaniyan@rhbgroup.com" "RHBInsurance-CUSTCARE@rhbbank.com.my";
        %let _cc         = "support.diamondapplication@rhbgroup.com" 
                           "guru.prasad.geddam@rhbgroup.com" 
                           "ashraf.shaik@rhbgroup.com" 
                           "wong.hung.kong@rhbgroup.com";
		%let _bcc        = "melissa.ong@rhbgroup.com" 
                           "terry.yap@rhbgroup.com";
	%end;
    %else %do;
        %let _subject    = [SASBot] PENDING – SPIKPA Statistic Awaiting Completion / Processing;
		%let _importance = normal;
        %let _to         = "jeeva.rajan.subramaniyan@rhbgroup.com" "RHBInsurance-CUSTCARE@rhbbank.com.my";
        %let _cc         = "support.diamondapplication@rhbgroup.com" 
                           "guru.prasad.geddam@rhbgroup.com" 
                           "ashraf.shaik@rhbgroup.com" 
                           "wong.hung.kong@rhbgroup.com";
		%let _bcc        = "melissa.ong@rhbgroup.com";
    %end;


    /* Step 2: Define the email fileref */
    filename myemail email
        to=(&_to)
        cc=(&_cc)
        bcc=(&_bcc)
        subject="&_subject"
        importance="&_importance"
        content_type="text/html"
        type='text/html';

    /* Step 3: Compose the email body */
    data _null_;
        file myemail;
		put "Hi Jeeva & Custcare Support Team,";
		put;
        put "[NOTICES]: This email is AUTO-GENERATED by the Integration COE Team.";
		put;
		put "Techinical Support: Jeeva (SA)";
		put "Status Follow-up  : Custcare Team";
		put;
		%if &count_status_failed > 0 %then %do;
			put "(FAILURE DETECTED)"
			put;
			put "Your technical assistance is highly required to resolve these failures.";
			put;
		%end;
		%else %if &count_status > 0 %then %do;
			put "(PENDING DETECTED)"
			put;
			put "Some SPIKPA batches are still processing. Please monitor until completion.";
    		put "No action required at this moment.";
			put;
		%end;

        put "Please find the SPIKPA Integration monitoring summary for date range between &DWMY_dateFrom. until &DWMY_dateTo.:";
		put;

		%do i = 1 %to &status_total;
			put @5 "- " "Status: &status&i" @35 "Count: &count&i";
		%end;

		put;
        put "For details, please refer to the Excel document below:";
        put "%sysfunc(catx(\, &shrdFldrPth_expt.,SPIKPA_Export_File_%sysfunc(date(),date9.).xlsx))";
		put;
        put "Thank you,";
		put "Integration COE Team [SASBot]";
    run;

%mend Email_Process_GIS;

/* Call Macro */
%put NOTE: (%nowTS)-[INFO]: EML - Execute MACRO (Email_Process_GIS);
%Email_Process_GIS;

%put NOTE: (%nowTS)-[INFO]: (Email) EML - END;

%LET _CLIENTTASKLABEL=;
%LET _CLIENTPROCESSFLOWNAME=;
%LET _CLIENTPROJECTPATH=;
%LET _CLIENTPROJECTPATHHOST=;
%LET _CLIENTPROJECTNAME=;
%LET _SASPROGRAMFILE=;
%LET _SASPROGRAMFILEHOST=;


/*   START OF NODE: Update_Last_Exec_Dt   */
%LET _CLIENTTASKLABEL='Update_Last_Exec_Dt';
%LET _CLIENTPROCESSFLOWNAME='[Daily]-Spikpa';
%LET _CLIENTPROJECTPATH='D:\ReconRpt_AlanDesktop.egp';
%LET _CLIENTPROJECTPATHHOST='MYRHB-453228ICN';
%LET _CLIENTPROJECTNAME='ReconRpt_AlanDesktop.egp';
%LET _SASPROGRAMFILE='';
%LET _SASPROGRAMFILEHOST='';

/* Startup GIS connection */
%include "\\10.188.1.93\ins1\INS2-IT-Dev\Integration_COE\6.Intergration_Recon_Report\SAS_Related\sas_connection.txt";

%macro nowTS;
	%sysfunc(putn(%sysfunc(datetime()),datetime23.3))
%mend nowTS;

%put NOTE: (%nowTS)-[INFO]: (Update_Last_Exec_Dt) ULD - START;

PROC SQL NOPRINT;

UPDATE SF.lastExecDT SET LAST_EXEC_DATE = PUT(TODAY(),DATE9.) where MODULE = "SPIKPA";
SELECT *, PUT(TODAY(),DATE9.) AS TODAY_DT FROM SF.lastExecDT where MODULE = "SPIKPA";

QUIT;


%put NOTE: (%nowTS)-[INFO]: (Update_Last_Exec_Dt) ULD - END;

%LET _CLIENTTASKLABEL=;
%LET _CLIENTPROCESSFLOWNAME=;
%LET _CLIENTPROJECTPATH=;
%LET _CLIENTPROJECTPATHHOST=;
%LET _CLIENTPROJECTNAME=;
%LET _SASPROGRAMFILE=;
%LET _SASPROGRAMFILEHOST=;

;*';*";*/;quit;run;
ODS _ALL_ CLOSE;
